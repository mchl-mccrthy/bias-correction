# EQTM v1.0.0

Software for bias correcting historical gridded climate data using station observations via empirical quantile mapping, with optional trend mapping.

**Author:** Michael McCarthy

EQTM is implemented in Python and MATLAB. The Python implementation is the main implementation. It was ported from the original MATLAB implementation, against which it was validated. The MATLAB-Python comparison is reported in Appendix B of the [associated paper](#associated-paper).

## Associated paper

EQTM is described and evaluated in:

*EQTM v1.0.0: Empirical quantile and trend mapping with historical station and gridded climate data*. Manuscript in preparation.

## Reproducible archive

The release is archived on Zenodo in three linked records:

- **Andermatt-Zurich example application:** software and example input data
- **Switzerland example application:** software, input data, and results,
  including the figures and tables in the accompanying paper
- **Bias-corrected Switzerland climate data:** datasets and documentation

Both example applications contain the same software version. Large input
and output data files are not tracked in the GitHub repository.

## Quick start

Use the Andermatt-Zurich example application, or place its gridded and station
input files in `input_data/andermatt_zurich_1981_2020/gridded/` and
`input_data/andermatt_zurich_1981_2020/station/`, respectively.

Run the commands below from the repository root. Both runners apply the bias
correction, compute diagnostics, and make plots and tables.

### Python

Use Python 3.10 or later. On Windows:

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -e .
.\.venv\Scripts\python.exe -m scripts.run_eqtm
```

On Linux:

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -e .
.venv/bin/python -m scripts.run_eqtm
```

The [Windows walkthrough](docs/example_setup_windows.md) provides additional
setup and troubleshooting help.

### MATLAB

```matlab
run('matlab/run_eqtm.m')
```

The MATLAB implementation was developed and tested in MATLAB 2022a.

## Further instructions

For configuration, data requirements, and diagnostic output details, see the
[usage guide](docs/usage.md).

To reproduce the figures and tables in the associated paper, see the
[Switzerland example application instructions](docs/usage.md#switzerland-example-application).
