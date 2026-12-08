# EQTM usage

For installation and example commands, see the [README](../README.md).

## Workflow

1. `biascorrect` corrects the raw gridded data using station observations.
2. `makediagnostics` compares the raw and corrected grids with station observations.
3. `makeplots` produces diagnostic figures.

Enable `write_output` for a complete run: diagnostics read the corrected NetCDF file.

## Configuration

Workflow settings are defined in the example configuration files in
`matlab/config/` and `scripts/`.

| Setting | Description |
|---------|-------------|
| `clim_var_name` | Climate variable name in both the NetCDF and station files |
| `qmf_period` | Quantile mapping period (`whole`, `seasonal`, or `monthly`) |
| `bc_type` | Bias-correction type (`additive` or `multiplicative`) |
| `trend_mapping` | Enable or disable trend mapping (`true` or `false`) |
| `trend_window` | Moving-average window length used for trend estimation |
| `agg_method` | Annual aggregation method (`mean` or `sum`) |
| `write_output` | Write the corrected NetCDF file |
| `n_quantiles` | Number of empirical quantiles |
| `idw_power` | Inverse-distance weighting exponent |
| `idw_alpha` | Elevation scaling for IDW distances; `0` uses horizontal distances only |
| `multiplicative_epsilon` | Offset used for multiplicative detrending/retrending |
| `use_parallel` | Enable parallel processing over time steps |
| `n_workers` | Number of parallel workers (`None` in Python or `[]` in MATLAB uses the environment default) |
| `keep_grid_biases` | Keep interpolated quantile-mapping bias grids in results |
| `coordinate_system` | Coordinate type for IDW distances (`geographic` or `projected`) |

Both implementations parallelise quantile mapping over independent time steps
using separate worker processes. In Python on Windows, run a parallel workflow from a
script protected by `if __name__ == "__main__":`, as in the supplied runners.

## Data requirements

- Raw gridded NetCDF files contain `time` and one coordinate pair:
  `x`/`y`, `lon`/`lat`, or `longitude`/`latitude`.
- Station observations cover the same period as the gridded dataset and use
  `NaN` for missing values.
- Station climate-data columns define the stations used in a run. The station
  coordinate file must contain a `station` column with matching names; extra
  stations in the coordinate file are ignored.
- The climate variable name is consistent between the NetCDF and station datasets.

## Notes

- When station trend corrections are unavailable, the trend correction is set to a neutral value so the raw gridded trend is retained.
- For geographic coordinates, IDW distances are calculated using great-circle distance. For projected coordinates, they are calculated using Euclidean distance.
- Each station's quantile and trend corrections are anchored at the centre of
  its nearest raw grid cell, using that cell's elevation for elevation-aware
  IDW. The observed station coordinates and elevations are not changed.
  If stations for the same variable share a cell, EQTM warns once, fits each
  station separately, and averages their available corrections at each time
  step before interpolating from that cell.
- With elevation-aware IDW (`idw_alpha > 0`), projected coordinates and
  elevation are assumed to be in metres.
- Quantile and yearly MAE diagnostics compare station values with gridded
  values extracted at station locations.
- Time-specific station corrections are linearly interpolated between
  corrections at adjacent empirical raw-grid quantiles. Values outside the
  fitted range use the nearest endpoint correction; repeated raw quantiles
  retain the correction at their first occurrence.
- For multiplicative correction, a zero raw quantile is assigned the neutral
  factor 1. This preserves zero values without allowing an undefined ratio to
  distort the spatial interpolation; EQTM does not adjust wet-day occurrence.

## Diagnostic tables

`makediagnostics` writes `<variable>_diagnostics_summary.csv` in `overview/`
and `<station>_<variable>_diagnostics_summary.csv` in `individual_stations/`,
both under `file_path_figures_tables`. Each table compares raw and corrected data.

Station tables use coincident valid years for observed and model yearly means.
Overview tables report the domain yearly mean and the Theil-Sen slope of the
yearly spatial-average series. Geographic grids use weights proportional to
the cosine of latitude; projected grids use equal weights. Overview errors
give each station equal weight (AE per station becomes MAE in the overview).

CSV headings use plain-text units. For precipitation in `mm day^-1` with sum
aggregation, quantile MAE uses `mm day^-1`, yearly means and yearly MAE use
`mm year^-1`, and trends and trend errors use `mm year^-2`.

## Switzerland example application

The Switzerland example application uses separate configurations in
`paper/scripts/`. It requires substantially more memory than the
Andermatt-Zurich example and is intended to be run on a compute node. The
full run requires MATLAB on the system path for the implementation comparison:

```sh
python -m paper.scripts.run_paper_all
```

To regenerate the paper's figures and in-sample table from existing outputs:

```sh
python -m paper.scripts.make_outputs
```

### Individual scripts and CSV outputs

Run any individual script in [`paper/scripts/`](../paper/scripts) with
`python -m paper.scripts.<name>`. Use `run_eqtm_tas` or `run_eqtm_pr` for one
variable, `cross_validation` for the five-fold experiments, or
`compare_matlab_python` for the implementation comparison.

The in-sample and cross-validation summary CSVs have three method rows and
six metric columns, with units in the headings. The fold-level CSV and the
MATLAB-Python comparison use separate unit columns.
