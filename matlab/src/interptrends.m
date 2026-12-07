% Apply interpolated station trend corrections to the local grid trend
function grid_trends_out = interptrends(station_trends,anchors,...
    grid_trends,bc_type)

% Count the time steps in the station trends
n_timesteps = size(station_trends,1);

% Preallocate space for trends
grid_trends_out = zeros(size(grid_trends));

% Compare the station trends with those at their calibration cells
for i_timestep = 1:n_timesteps
    grid = grid_trends(:,:,i_timestep);
    grid_at_stations = reshape(grid(anchors.station_cells),1,[]);
    stn_vals = station_trends(i_timestep,:);

    % If station trend corrections are unavailable, use a neutral
    % correction so the raw gridded trend is retained
    if strcmp(bc_type,'additive')
        corr_vals = stn_vals-grid_at_stations;
        neutral = 0;
    else
        corr_vals = stn_vals./grid_at_stations;
        neutral = 1;
    end

    % Interpolate the correction from the calibration cells
    corr_grid = reshape(...
        interpanchors(anchors,corr_vals,neutral),size(grid));

    % Correct trends
    if strcmp(bc_type,'additive')
        grid_trends_out(:,:,i_timestep) = ...
            grid_trends(:,:,i_timestep)+corr_grid;
    else
        grid_trends_out(:,:,i_timestep) = ...
            grid_trends(:,:,i_timestep).*corr_grid;
    end
end
end
