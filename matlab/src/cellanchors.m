% Group stations by calibration cell and calculate interpolation weights
function anchors = cellanchors(station_x,station_y,grid_x,grid_y,grid_z,...
    coordinate_system,alpha,power,station_names,variable)

% Anchor each station correction at its calibration cell
[r,c] = indexofclosest2(station_x,station_y,grid_x,grid_y);
anchors.station_cells = sub2ind(size(grid_x),r(:),c(:));
[cells,~,groups] = unique(anchors.station_cells);
anchors.cells = cells;
anchors.groups = groups;

% Warn when several stations contribute to one calibration cell
shared = find(accumarray(groups,1)>1);
if ~isempty(shared)
    labels = strings(size(shared));
    for k = 1:numel(shared)
        cell_idx = cells(shared(k));
        labels(k) = sprintf('(%g, %g): %s',grid_x(cell_idx),...
            grid_y(cell_idx),...
            strjoin(string(station_names(groups==shared(k))),', '));
    end
    warning('EQTM:SharedCell',...
        '%s: averaging corrections in shared grid cells (x, y): %s',...
        variable,strjoin(labels,'; '));
end

% Use the cell elevation when weighting by elevation
anchor_z = [];
if alpha > 0
    if isempty(grid_z) || any(~isfinite(grid_z(cells)))
        error('Elevation-aware IDW requires finite grid elevation at every anchor.')
    end
    anchor_z = grid_z(cells);
end

% Calculate distances from each grid cell to the correction anchors
D = getdistances(grid_x(:),grid_y(:),grid_x(cells),grid_y(cells),...
    coordinate_system,grid_z(:),anchor_z,alpha);

% Set placeholder distances at anchors; interpanchors handles exact hits
D(sub2ind(size(D),cells,(1:numel(cells))')) = 1;
W = (D./min(D,[],2)).^-power;
anchors.weights = W./sum(W,2);
end
