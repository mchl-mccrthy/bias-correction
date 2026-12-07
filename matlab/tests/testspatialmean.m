% Test spatial averages with latitude weighting and missing values
function tests = testspatialmean

% Collect the local spatial mean tests
tests = functiontests(localfunctions);
end

% Test the weights for geographic cells
function testGeographicWeights(testCase)

% Compare grid rows at two latitudes
grid_y = [0 0;60 60];
grid = [0 0;10 10];
verifyEqual(testCase,spatialmean(grid,grid_y,'geographic'),10/3,...
    'AbsTol',1e-12);
verifyEqual(testCase,spatialmean(grid,grid_y,'projected'),5,...
    'AbsTol',1e-12);
end

% Test spatial averages with missing cells
function testMissingCells(testCase)

% Set up the latitude grid for the missing-cell test
grid_y = [0 0;60 60];
grid = cat(3,[0 0;10 10],[NaN NaN;10 10]);
verifyEqual(testCase,spatialmean(grid,grid_y,'geographic'),[10/3;10],...
    'AbsTol',1e-12);
end
