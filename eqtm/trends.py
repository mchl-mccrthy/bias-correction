from __future__ import annotations

import numpy as np
import pandas as pd

from .spatial import CellAnchors


def gettrends(clim_data: np.ndarray, axis: int, window: int) -> np.ndarray:
    moved = np.moveaxis(clim_data, axis, 0)
    flat = moved.reshape(moved.shape[0], -1)
    trend = (
        pd.DataFrame(flat)
        .rolling(window=window, min_periods=1, center=True)
        .mean()
        .to_numpy()
    )
    return np.moveaxis(trend.reshape(moved.shape), 0, axis)


def detrendclimdata(clim_data: np.ndarray, trends: np.ndarray, bc_type: str, multiplicative_epsilon: float) -> np.ndarray:
    if bc_type == "additive":
        return clim_data - trends
    return (clim_data + multiplicative_epsilon) / (trends + multiplicative_epsilon)


def retrendclimdata(clim_data: np.ndarray, trends: np.ndarray, bc_type: str, multiplicative_epsilon: float) -> np.ndarray:
    if bc_type == "additive":
        return clim_data + trends
    out = clim_data * (trends + multiplicative_epsilon) - multiplicative_epsilon
    valid = ~np.isnan(out)
    out[valid] = np.maximum(out[valid], 0)
    return out


def interptrends(
    station_trends: np.ndarray,
    anchors: CellAnchors,
    grid_trends: np.ndarray,
    bc_type: str,
) -> np.ndarray:
    n_timesteps = station_trends.shape[0]
    out = np.empty(grid_trends.shape, dtype=float)
    rows, cols = np.unravel_index(anchors.station_cells, out.shape[:2])

    for i_time in range(n_timesteps):
        grid_at_stations = grid_trends[rows, cols, i_time]
        stn_vals = station_trends[i_time, :]
        if bc_type == "additive":
            corr_vals = stn_vals - grid_at_stations
        else:
            with np.errstate(divide="ignore", invalid="ignore"):
                corr_vals = stn_vals / grid_at_stations
        corr_grid = anchors.interpolate(corr_vals, neutral=0 if bc_type == "additive" else 1).reshape(out.shape[:2])
        if bc_type == "additive":
            out[:, :, i_time] = grid_trends[:, :, i_time] + corr_grid
        else:
            out[:, :, i_time] = grid_trends[:, :, i_time] * corr_grid
    return out
