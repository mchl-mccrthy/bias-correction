% Bias correct climate data

% - Raw climate data need to be stored: x/lon/longitude, y/lat/latitude,
%   time. This is the standard used by ECMWF
% - Station data are assumed to be in same time zone as gridded climate
%   data
% - Station data should cover the same time period as the gridded data,
%   without any missing days, but NaNs are allowed
% - clim_var_name should be the same in both station data and NetCDF file

% Add the workflow functions and example configurations
script_path = fileparts(mfilename('fullpath'));
addpath(fullfile(script_path,'src'))
addpath(fullfile(script_path,'config'))

% Load configuration
cfg = config_andermatt_zurich_tas();

% Correct the gridded climate data
results = biascorrect(cfg);

% Make diagnostics
diagnostics = makediagnostics(cfg);

% Plot results
makeplots(diagnostics,cfg);
