% Test how station corrections are anchored to grid cells
function tests = testcellanchors

% Collect the local anchor tests
tests = functiontests(localfunctions);
end

% Set up the MATLAB path for the anchor tests
function setupOnce(~)

% Add the workflow source directory
addpath(fullfile(fileparts(mfilename('fullpath')),'..','src'));
end

% Test interpolation when two stations share a cell
function testSharedCell(testCase)

% Construct a grid with two stations at the same anchor
[x,y] = meshgrid(0:2,0:1);
make = @() cellanchors([1.9;.1;.2],[.1;.1;.2],x,y,10*x,...
    'projected',10,1,{'C','A','B'},'pr');
verifyWarning(testCase,make,'EQTM:SharedCell');
a = make();
raw = 2*ones(size(x));
q = ones(1,3);
for typ = {'additive','multiplicative'}
    for vals = {[8,2,6],[8,2,NaN]}
        v = vals{1};
        expected = [mean(v(2:3),'omitnan'),0,8];
        expected(2) = mean(expected([1,3]));
        [~,b] = mapquantilestimestep(raw,a,q,v,datetime(2000,1,1),'whole',typ{1});
        verifyEqual(testCase,b(1,:),expected,'AbsTol',1e-12);
        if strcmp(typ{1},'additive')
            st = 2+v; target = 2+expected;
        else
            st = 2*v; target = 2*expected;
        end
        t = interptrends(st,a,raw,typ{1});
        verifyEqual(testCase,t(1,:),target,'AbsTol',1e-12);
    end
end
b = reshape(interpanchors(a,[8,NaN,NaN]),size(x));
verifyEqual(testCase,b(1,:),[8,8,8],'AbsTol',1e-12);
b = reshape(interpanchors(a,[8,NaN,NaN],1),size(x));
verifyEqual(testCase,b(1,:),[1,4.5,8],'AbsTol',1e-12);
end

% Test how grid elevation affects anchor distances
function testGridElevation(testCase)

% Construct the grid used to check elevation weighting
[x,y] = meshgrid(0:2,0:1);
a = cellanchors([1.9;.1],[.1;.1],x,y,[0,0,10;0,0,10],...
    'projected',1,1,{'B','A'},'tas');
b = reshape(interpanchors(a,[8,2]),size(x));
verifyEqual(testCase,b(1,:),[2,(2+8/sqrt(101))/(1+1/sqrt(101)),8],'AbsTol',1e-12);
end
