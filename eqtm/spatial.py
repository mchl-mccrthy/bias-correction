from __future__ import annotations

from dataclasses import dataclass
import warnings

import numpy as np


@dataclass
class CellAnchors:
    station_cells: np.ndarray
    cells: np.ndarray
    groups: np.ndarray
    weights: np.ndarray

    def interpolate(self, corrections, neutral=None):
        """Average finite corrections per occupied cell, then apply IDW."""
        valid = np.isfinite(corrections)
        if self.cells.size == self.station_cells.size:
            values = np.empty(self.cells.size)
            values[self.groups] = np.where(valid, corrections, np.nan)
        else:
            counts = np.bincount(self.groups[valid], minlength=self.cells.size)
            sums = np.bincount(self.groups[valid], weights=corrections[valid], minlength=self.cells.size)
            values = np.divide(sums, counts, out=np.full_like(sums, np.nan, dtype=float), where=counts > 0)
        valid = np.isfinite(values)
        if neutral is not None:
            values[~valid] = neutral
            valid[:] = True
        if valid.all():
            out = self.weights @ values
        elif valid.any():
            w = self.weights[:, valid]
            out = (w @ values[valid]) / w.sum(axis=1)
        else:
            return np.zeros(self.weights.shape[0])  # Existing empty quantile-IDW result.
        out[self.cells[valid]] = values[valid]
        return out


def cellanchors(station_x, station_y, grid_x, grid_y, grid_z, coordinate_system,
                alpha, power, station_names, variable):
    rows, cols = indexofclosest2(station_x, station_y, grid_x, grid_y)
    station_cells = np.ravel_multi_index((rows, cols), grid_x.shape)
    cells, groups, counts = np.unique(station_cells, return_inverse=True, return_counts=True)
    x, y = grid_x.ravel(), grid_y.ravel()
    shared = [f"({x[cell]}, {y[cell]}): " + ", ".join(np.asarray(station_names)[station_cells == cell])
              for cell in cells[counts > 1]]
    if shared:
        warnings.warn(f"{variable}: averaging corrections in shared grid cells (x, y): "
                      + "; ".join(shared), UserWarning, stacklevel=2)
    z = None if grid_z is None else grid_z.ravel()
    if alpha > 0 and (z is None or not np.isfinite(z[cells]).all()):
        raise ValueError("Elevation-aware IDW requires finite grid elevation at every anchor.")
    d = getdistances(x, y, x[cells], y[cells], coordinate_system, z,
                     None if z is None else z[cells], alpha)
    # Exact hits are assigned after interpolation. Use a finite placeholder
    # here so other anchors can still contribute when the local QMF is missing.
    d[cells, np.arange(len(cells))] = 1
    d /= d.min(axis=1, keepdims=True)
    np.power(d, -power, out=d)
    d /= d.sum(axis=1, keepdims=True)
    return CellAnchors(station_cells, cells, groups, d)


def spatialmean(
    grid: np.ndarray,
    grid_y: np.ndarray,
    coordinate_system: str,
    chunk_size: int = 64,
) -> np.ndarray:
    """Area-weighted spatial mean over the first two grid dimensions."""
    grid = np.asarray(grid)
    grid_y = np.asarray(grid_y)
    if grid.shape[:2] != grid_y.shape:
        raise ValueError("grid_y must match the first two dimensions of grid.")
    if coordinate_system == "geographic":
        weights = np.cos(np.deg2rad(grid_y))
    elif coordinate_system == "projected":
        weights = np.ones_like(grid_y, dtype=float)
    else:
        raise ValueError("coordinate_system must be 'projected' or 'geographic'.")

    trailing_shape = grid.shape[2:]
    flat_grid = grid.reshape(np.prod(grid.shape[:2]), -1)
    flat_weights = weights.reshape(-1, 1)
    out = np.full(flat_grid.shape[1], np.nan, dtype=float)
    for start in range(0, flat_grid.shape[1], chunk_size):
        stop = min(start + chunk_size, flat_grid.shape[1])
        values = flat_grid[:, start:stop]
        valid = np.isfinite(values)
        numerator = np.sum(np.where(valid, values, 0.0) * flat_weights, axis=0)
        denominator = np.sum(valid * flat_weights, axis=0)
        np.divide(
            numerator,
            denominator,
            out=out[start:stop],
            where=denominator > 0,
        )
    result = out.reshape(trailing_shape)
    return result.item() if result.ndim == 0 else result


def getdistances(
    x1: np.ndarray,
    y1: np.ndarray,
    x2: np.ndarray,
    y2: np.ndarray,
    coordinate_system: str,
    z1: np.ndarray | None = None,
    z2: np.ndarray | None = None,
    idw_alpha: float = 0.0,
) -> np.ndarray:
    if coordinate_system == "projected":
        d = np.sqrt((np.ravel(x1)[:, None] - np.ravel(x2)[None, :]) ** 2 +
                    (np.ravel(y1)[:, None] - np.ravel(y2)[None, :]) ** 2)
    elif coordinate_system == "geographic":
        earth_radius_m = 6_371_000.0
        lon1 = np.deg2rad(np.ravel(x1))[:, None]
        lat1 = np.deg2rad(np.ravel(y1))[:, None]
        lon2 = np.deg2rad(np.ravel(x2))[None, :]
        lat2 = np.deg2rad(np.ravel(y2))[None, :]
        dlon = lon2 - lon1
        dlat = lat2 - lat1
        a = np.sin(dlat / 2) ** 2 + np.cos(lat1) * np.cos(lat2) * np.sin(dlon / 2) ** 2
        d = 2 * earth_radius_m * np.arcsin(np.sqrt(a))
    else:
        raise ValueError("coordinate_system must be 'projected' or 'geographic'.")

    if idw_alpha > 0:
        if z1 is None or z2 is None:
            raise ValueError(
                "cfg.idw_alpha > 0 requires elevation in both grid and station data."
            )
        dz = np.ravel(z1)[:, None] - np.ravel(z2)[None, :]
        d = np.sqrt(d**2 + (idw_alpha * dz) ** 2)

    d[d == 0] = np.finfo(float).eps
    return d


def indexofclosest2(xq: np.ndarray, yq: np.ndarray, x: np.ndarray, y: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    query = np.column_stack([np.ravel(xq), np.ravel(yq)])
    grid = np.column_stack([x.ravel(), y.ravel()])
    dist2 = ((query[:, None, :] - grid[None, :, :]) ** 2).sum(axis=2)
    flat_index = np.argmin(dist2, axis=1)
    return np.unravel_index(flat_index, x.shape)


def idw_interpolate(distances: np.ndarray, values: np.ndarray, idw_power: float) -> np.ndarray:
    valid = np.isfinite(values)
    if not np.any(valid):
        return np.full(distances.shape[0], np.nan)
    d = distances[:, valid]
    v = values[valid]
    weights = d ** (-idw_power)
    weights = weights / weights.sum(axis=1, keepdims=True)
    return weights @ v
