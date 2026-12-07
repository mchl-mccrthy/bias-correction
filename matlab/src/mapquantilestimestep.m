% Evaluate and interpolate the station corrections for one time step
function [bc_grid_clim_var_timestep,grid_biases_timestep] = ...
    mapquantilestimestep(...
    raw_grid_clim_var_timestep,anchors,raw_quantiles,biases, ...
    raw_time_timestep,qmf_period,bc_type)

% Sample the raw field at each station's calibration cell
n_stations = numel(anchors.station_cells);
raw_station_clim_var_timestep = ...
    raw_grid_clim_var_timestep(anchors.station_cells);

% Select the calibration period for this time step
if strcmp(qmf_period,'whole')
    i_period = 1;
elseif strcmp(qmf_period,'seasonal')
    i_period = season(raw_time_timestep);
elseif strcmp(qmf_period,'monthly')
    i_period = month(raw_time_timestep);
end

% Evaluate each station's correction at its sampled grid value
station_biases_timestep = nan(1,n_stations);
for i_station = 1:n_stations
    station_biases_timestep(i_station) = interpolatequantilebias(...
        raw_station_clim_var_timestep(i_station),...
        raw_quantiles(:,i_station,i_period),...
        biases(:,i_station,i_period));
end

% Interpolate biases to grid
grid_biases_timestep = reshape(...
    interpanchors(anchors,station_biases_timestep),...
    size(raw_grid_clim_var_timestep));

% Keep multiplicative correction factors nonnegative
if strcmp(bc_type,'multiplicative')
    grid_biases_timestep(grid_biases_timestep < 0) = 0;
end

% Apply the correction field for this time step
if strcmp(bc_type,'multiplicative')
    bc_grid_clim_var_timestep = ...
        grid_biases_timestep.*raw_grid_clim_var_timestep;
elseif strcmp(bc_type,'additive')
    bc_grid_clim_var_timestep = ...
        grid_biases_timestep+raw_grid_clim_var_timestep;
end
end
