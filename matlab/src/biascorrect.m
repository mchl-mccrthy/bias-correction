% Bias correct gridded climate data
function results = biascorrect(cfg)

% Display progress
disp('Bias correcting climate data')

% Validate workflow configuration
validateconfig(cfg)

% Unpack config
clim_var_name = cfg.clim_var_name;
qmf_period = cfg.qmf_period;
bc_type = cfg.bc_type;
trend_mapping = cfg.trend_mapping;
trend_window = cfg.trend_window;
write_output = cfg.write_output;
n_quantiles = cfg.n_quantiles;
idw_power = cfg.idw_power;
idw_alpha = cfg.idw_alpha;

% Read the execution settings and numerical options
use_parallel = cfg.use_parallel;
n_workers = cfg.n_workers;
multiplicative_epsilon = cfg.multiplicative_epsilon;
keep_grid_biases = cfg.keep_grid_biases;
coordinate_system = cfg.coordinate_system;

% Locate the input and output files
file_path_station_coords = cfg.file_path_station_coords;
file_path_station_clim_var = cfg.file_path_station_clim_var;
file_path_raw_data = cfg.file_path_raw_data;
file_path_bc_data = cfg.file_path_bc_data;

% Start parallel pool if requested
if use_parallel && isempty(gcp('nocreate'))
    if isempty(n_workers)
        parpool;
    else
        parpool(n_workers);
    end
end

% Load the station observations and the raw grid
[station_clim_var,~,station_x,station_y,~,station_time] = ...
    loadstationdata(...
    file_path_station_clim_var,file_path_station_coords);

% Read the raw climate field, grid coordinates and time axis
[raw_grid_clim_var,grid_x,grid_y,grid_z,raw_time] = loadgriddata(...
    file_path_raw_data,clim_var_name);

% Anchor each correction at the grid cell used to fit it
anchors = cellanchors(station_x,station_y,grid_x,grid_y,grid_z,...
    coordinate_system,idw_alpha,idw_power,...
    station_clim_var.Properties.VariableNames,clim_var_name);

% Get trends in raw and station data
if trend_mapping
    raw_grid_trends = gettrends(raw_grid_clim_var,3,trend_window);
    station_trends = gettrends(station_clim_var{:,:},1,trend_window);
end

% Detrend raw and station data
if trend_mapping
    raw_grid_clim_var = detrendclimdata(...
        raw_grid_clim_var,raw_grid_trends,bc_type,multiplicative_epsilon);
    station_clim_var{:,:} = detrendclimdata(...
        station_clim_var{:,:},station_trends,bc_type,...
            multiplicative_epsilon);
end

% Fit station quantile mappings using coincident observations and grid
% values
qmfs = getqmfs(station_clim_var,anchors.station_cells,...
    station_time,raw_grid_clim_var,...
    raw_time,qmf_period,n_quantiles);

% Request the full bias field only when it is needed as an output
if keep_grid_biases
    [bc_grid_clim_var,grid_biases] = mapquantiles(...
        raw_grid_clim_var,anchors,qmfs,bc_type,qmf_period,...
            raw_time,use_parallel);
else
    bc_grid_clim_var = mapquantiles(...
        raw_grid_clim_var,anchors,qmfs,bc_type,qmf_period,...
            raw_time,use_parallel);
end

% Interpolate station trend corrections and reconstruct the gridded trend
if trend_mapping
    station_grid_trends = interptrends(station_trends,...
        anchors,raw_grid_trends,bc_type);
end

% Clear raw climate data to save memory
clear raw_grid_clim_var

% Retrend bias corrected data
if trend_mapping
    bc_grid_clim_var = retrendclimdata(...
        bc_grid_clim_var,station_grid_trends,bc_type,...
            multiplicative_epsilon);
end

% Clear raw trends to save memory
clear raw_grid_trends

% Clear station grid trends to save memory
clear station_grid_trends

% Write the bias-corrected data to the output NetCDF file
if write_output
    savebcdata(...
        bc_grid_clim_var,file_path_raw_data,file_path_bc_data,...
            clim_var_name,cfg)
end

% Return useful outputs
results.write_output = cfg.write_output;
results.file_path_bc_data = file_path_bc_data;
results.mean_bc_grid_clim_var = mean(...
    spatialmean(bc_grid_clim_var,grid_y,coordinate_system),'omitnan');
if keep_grid_biases
    results.grid_biases = grid_biases;
end

% Display progress
disp('Bias correction completed')
end
