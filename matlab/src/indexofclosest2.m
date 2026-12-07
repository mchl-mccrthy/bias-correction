% Find the row and column of the closest grid point for each query
function [row,col] = indexofclosest2(xq,yq,x,y)

% Get x, y and query x, y into correct format
xyQ = [xq,yq];
xy = [x(:),y(:)];

% Search for closest points
k = dsearchn(xy,xyQ);

% Get rows and columns
[nRows,nCols] = size(x);
[row,col] = ind2sub([nRows,nCols],k);
end
