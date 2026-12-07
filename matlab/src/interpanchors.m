% Interpolate corrections from calibration cells to the grid
function out = interpanchors(anchors,corrections,neutral)

% Average finite corrections at shared cells before weighting the cells
values = corrections(:);
keep = isfinite(values);
n = numel(anchors.cells);
if n == numel(values)
    values(~keep) = NaN;
    values(anchors.groups) = values;
else
    values = accumarray(anchors.groups(keep),values(keep),[n,1],@mean,NaN);
end

% Use a neutral correction for missing anchors when requested
valid = isfinite(values);
if nargin == 3
    values(~valid) = neutral;
    valid(:) = true;
end

% Renormalise the weights if only some anchors have corrections
if all(valid)
    out = anchors.weights*values;
elseif any(valid)
    W = anchors.weights(:,valid);
    out = (W*values(valid))./sum(W,2);
else
    out = zeros(size(anchors.weights,1),1);
end

% Restore each valid anchor's own correction at its grid cell
out(anchors.cells(valid)) = values(valid);
end
