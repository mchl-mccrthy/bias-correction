% Map station quantile corrections to the grid at each time step
function [bc_grid_clim_var,grid_biases] = mapquantiles(...
    raw_grid_clim_var,anchors,qmfs,bc_type,qmf_period,raw_time,...
    use_parallel)

% Get quantiles
station_quantiles = qmfs.station_quantiles;
raw_quantiles = qmfs.raw_quantiles;

% Get biases
biases = getquantilebiases(station_quantiles,raw_quantiles,bc_type);

% Get grid dimensions
n_rows = size(raw_grid_clim_var,1);
n_cols = size(raw_grid_clim_var,2);
n_timesteps = size(raw_grid_clim_var,3);

% Preserve the raw array's numeric class in the corrected field
bc_grid_clim_var = nan(n_rows,n_cols,n_timesteps,class(raw_grid_clim_var));

% Allocate the full correction field only if the caller requests it
if nargout > 1
    grid_biases = nan(n_rows,n_cols,n_timesteps,class(raw_grid_clim_var));

    % Retain both the corrected field and its biases at each time step
    if use_parallel
        parfor i_timestep = 1:n_timesteps
            [bc_grid_clim_var(:,:,i_timestep), ...
                grid_biases(:,:,i_timestep)] = mapquantilestimestep(...
                raw_grid_clim_var(:,:,i_timestep),anchors, ...
                raw_quantiles,biases,raw_time(i_timestep),qmf_period, ...
                bc_type);
        end
    else
        for i_timestep = 1:n_timesteps
            [bc_grid_clim_var(:,:,i_timestep), ...
                grid_biases(:,:,i_timestep)] = mapquantilestimestep(...
                raw_grid_clim_var(:,:,i_timestep),anchors, ...
                raw_quantiles,biases,raw_time(i_timestep),qmf_period, ...
                bc_type);
        end
    end
else

    % Compute only the corrected field when biases are not requested
    if use_parallel
        parfor i_timestep = 1:n_timesteps
            bc_grid_clim_var(:,:,i_timestep) = mapquantilestimestep(...
                raw_grid_clim_var(:,:,i_timestep),anchors, ...
                raw_quantiles,biases,raw_time(i_timestep),qmf_period, ...
                bc_type);
        end
    else
        for i_timestep = 1:n_timesteps
            bc_grid_clim_var(:,:,i_timestep) = mapquantilestimestep(...
                raw_grid_clim_var(:,:,i_timestep),anchors, ...
                raw_quantiles,biases,raw_time(i_timestep),qmf_period, ...
                bc_type);
        end
    end
end
end
