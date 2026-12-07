% Plot station availability
function plotstationavailability(station_clim_var,station_coords,...
    station_time,file_path_figures_tables,clim_var_name)

% Allocate half a centimetre of plot height per station
figure()
n_stations = width(station_clim_var);
plot_height = 0.5*n_stations;

% Mark the available records and label each station
for i_station = 1:n_stations
    scatter(station_time, ...
        station_clim_var{:,i_station}./station_clim_var{:,i_station} ...
        *i_station, 10, 'blue');
    hold on
    text(station_time(end)+calyears(1), i_station, ...
        station_coords.station{i_station}, ...
        'Interpreter','none', 'FontSize',7)
end

% Set the time range and scale the figure to the station count
xlim([station_time(1) station_time(end)])
ylim([0 n_stations+1])
yticklabels([])
title('Station availability')
formatfigure(gcf,5,plot_height,4)
print(gcf, fullfile(file_path_figures_tables, [clim_var_name ...
    '_station_availability.png']), '-dpng','-r300');
end
