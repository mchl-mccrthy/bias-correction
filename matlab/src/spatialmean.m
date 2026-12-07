% Calculate spatial means using cell-area weights for geographic grids
function out = spatialmean(grid,grid_y,coordinate_system)

% Check that the latitude grid matches the spatial dimensions
if ~isequal(size(grid,[1 2]),size(grid_y))
    error('grid_y must match the first two dimensions of grid.')
end

% Weight geographic cells by area and projected cells equally
if strcmp(coordinate_system,'geographic')
    weights = cosd(grid_y);
elseif strcmp(coordinate_system,'projected')
    weights = ones(size(grid_y));
else
    error('coordinate_system must be ''projected'' or ''geographic''.')
end

% Flatten the horizontal grid while retaining the other dimensions
n_cells = numel(weights);
grid_2d = reshape(grid,n_cells,[]);
weights = weights(:);
out_values = NaN(size(grid_2d,2),1);
chunk_size = 64;

% Average finite values in blocks to limit temporary memory use
for first = 1:chunk_size:size(grid_2d,2)
    last = min(first+chunk_size-1,size(grid_2d,2));
    values = double(grid_2d(:,first:last));
    valid = isfinite(values);
    values(~valid) = 0;
    numerator = sum(values.*weights,1);
    denominator = sum(valid.*weights,1);
    chunk = numerator./denominator;
    chunk(denominator == 0) = NaN;
    out_values(first:last) = chunk;
end

% Restore the non-spatial dimensions of the result
if ismatrix(grid)
    out = out_values(1);
else
    grid_size = size(grid);
    out = squeeze(reshape(out_values,[1 1 grid_size(3:end)]));
end
end
