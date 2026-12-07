% Fit station and nearest-cell quantiles for each calibration period
function qmfs = getqmfs(station_clim_var,station_cells,station_time,...
    raw_clim_var,raw_time,qmf_period,n_quantiles)

% Check station time and raw time match
if ~isequal(station_time(:),raw_time(:))
    error('Station and grid time vectors must match exactly.')
end

% Get periods
if strcmp(qmf_period,'whole')
    periods = 1;
elseif strcmp(qmf_period,'seasonal')
    periods = 1:4;
elseif strcmp(qmf_period,'monthly')
    periods = 1:12;
end

% Identify the grid indices and calibration periods for the fits
n_stations = numel(station_cells);
[rows,cols] = ind2sub(...
    [size(raw_clim_var,1),size(raw_clim_var,2)],station_cells);
n_periods = length(periods);

% Preallocate space for quantiles and probabilities
qmfs.probabilities = linspace(0,1,n_quantiles);
qmfs.station_quantiles = nan(n_quantiles,n_stations,n_periods);
qmfs.raw_quantiles = nan(n_quantiles,n_stations,n_periods);

% Fit the quantiles separately for each station
for i_station = 1:n_stations

    % Get station data
    station_clim_var_tmp = station_clim_var{:,i_station};

    % Extract the series from the grid cell used as the correction anchor
    raw_station_clim_var = squeeze(...
        raw_clim_var(rows(i_station),cols(i_station),:));

    % Select samples in the current calibration period
    for i_period = 1:n_periods
        if strcmp(qmf_period,'whole')
            cond = true(size(raw_time));
        elseif strcmp(qmf_period,'seasonal')
            cond = season(raw_time) == periods(i_period);
        elseif strcmp(qmf_period,'monthly')
            cond = month(raw_time) == periods(i_period);
        end

        % Get quantile mapping functions
        qmf = getqmf(...
            station_clim_var_tmp(cond), ...
            raw_station_clim_var(cond), ...
            n_quantiles);
        qmfs.station_quantiles(:,i_station,i_period) = ...
            qmf.station_quantiles;
        qmfs.raw_quantiles(:,i_station,i_period) = qmf.raw_quantiles;
    end
end
end
