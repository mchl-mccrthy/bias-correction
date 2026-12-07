% Configure the Andermatt-Zurich temperature example
function cfg = config_andermatt_zurich_tas()

% Locate the example files relative to this configuration
config_path = fileparts(mfilename('fullpath'));
repo_root = fileparts(fileparts(config_path));

% Select the climate variable, correction and yearly aggregation
cfg.clim_var_name = 'tas';
cfg.clim_var_long_name = 'Temperature';
cfg.clim_var_units = '\circC';

% Group quantiles by month, season or the whole period and choose
% additive or multiplicative correction
cfg.qmf_period = 'monthly';
cfg.bc_type = 'additive';
cfg.trend_mapping = true;

% Specify the moving-mean window in time steps
cfg.trend_window = 365*5;
cfg.agg_method = 'mean';
cfg.write_output = true;

% Set the quantile resolution and the spatial weighting parameters
cfg.n_quantiles = 1001;
cfg.idw_power = 1;

% Treat 100 m of elevation difference as 1 km of horizontal distance
cfg.idw_alpha = 10;

% Set the offset used for multiplicative detrending and retrending
cfg.multiplicative_epsilon = 0.1;

% Configure parallel processing; leave n_workers empty for the default
cfg.use_parallel = false;
cfg.n_workers = [];
cfg.keep_grid_biases = false;
cfg.coordinate_system = 'geographic';

% Locate the station and gridded inputs
cfg.file_path_station_coords = fullfile(repo_root,'input_data',...
    'andermatt_zurich_1981_2020','station',...
    'andermatt_zurich_coordinates.csv');
cfg.file_path_station_clim_var = fullfile(repo_root,'input_data',...
    'andermatt_zurich_1981_2020','station',...
    'andermatt_zurich_tas.csv');
cfg.file_path_raw_data = fullfile(repo_root,'input_data',...
    'andermatt_zurich_1981_2020','gridded',...
    'tas_andermatt_zurich_1981_2020.nc');

% Specify where to write the corrected data and diagnostics
cfg.file_path_bc_data = fullfile(repo_root,'output_data',...
    'andermatt_zurich_1981_2020','gridded',...
    'tas_bc_andermatt_zurich_1981_2020.nc');
cfg.file_path_figures_tables = fullfile(repo_root,'output_data',...
    'andermatt_zurich_1981_2020','figures_and_tables');
end
