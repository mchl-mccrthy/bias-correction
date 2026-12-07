% Test the station and domain diagnostic tables
function tests = testdiagnostictables

% Collect the local diagnostic table tests
tests = functiontests(localfunctions);
end

% Test station means over coincident records
function testCoincidentMeans(testCase)

% Create station and grid series with different gaps
station = array2table([1 NaN; NaN NaN; 3 NaN]);
raw = array2table([2 10; 100 10; NaN 10]);
bc = array2table([1.5 10; 100 10; 5 10]);
[obs_mean,raw_mean,bc_mean] = getstationmeans(station,raw,bc);
verifyEqual(testCase,obs_mean,[1 NaN]);
verifyEqual(testCase,raw_mean,[2 NaN]);
verifyEqual(testCase,bc_mean,[1.5 NaN]);
end

% Test the overview mean and slope columns
function testOverviewMeansAndSlopes(testCase)

% Build a summary from known station values
summary = makesummarytable('tas',[1 3],[-1 5],[1 3],...
    [2 4],[0 0],[3 5],[0 0],[10 20],[12 24],[10 20]);
verifyEqual(testCase,summary.Observed_mean,[15;15]);
verifyEqual(testCase,summary.Model_mean,[18;15]);
verifyEqual(testCase,summary.Observed_trend,[2;2]);
verifyEqual(testCase,summary.Model_trend,[2;2]);
verifyEqual(testCase,summary.MAE_trends,[2;0]);
end

% Test the slope estimator on arrays and with outliers
function testTheilSenSlopeIsRobustAndSupportsArrays(testCase)

% Set up a short time series with a known slope
years = [2000 2001 2002 2003];
values = [1 3 105 7];
verifyEqual(testCase,theilsenslope(years,values),2,'AbsTol',1e-12);
grid = reshape([values;4 NaN 4 4],1,2,4);
verifyEqual(testCase,theilsenslope(years,grid,3),[2 0],'AbsTol',1e-12);
end

% Test the diagnostic CSV exports
function testDiagnosticCsvFiles(testCase)

% Prepare a temporary output directory
folder = tempname;
mkdir(folder)
cleanup = onCleanup(@() rmdir(folder,'s'));
time = (datetime(2000,1,1):datetime(2002,12,31))';
values = year(time)-1999;
cfg.clim_var_name = 'tas';
cfg.clim_var_units = 'degC';
cfg.agg_method = 'mean';
cfg.coordinate_system = 'geographic';
cfg.file_path_raw_data = fullfile(folder,'raw.nc');
cfg.file_path_bc_data = fullfile(folder,'bc.nc');
cfg.file_path_station_coords = fullfile(folder,'coords.csv');
cfg.file_path_station_clim_var = fullfile(folder,'stations.csv');
cfg.file_path_figures_tables = folder;
writetable(table({'ALT';'SMA'},[8;9],[46;46],...
    'VariableNames',{'station','lon','lat'}),cfg.file_path_station_coords)
writetable(table(year(time),month(time),day(time),values,values,...
    'VariableNames',{'year','month','day','ALT','SMA'}),cfg.file_path_station_clim_var)
files = {cfg.file_path_raw_data,cfg.file_path_bc_data};
for k = 1:2
    file = files{k};
    nccreate(file,'lon','Dimensions',{'lon',2});
    ncwrite(file,'lon',[8;9]);
    nccreate(file,'lat','Dimensions',{'lat',2});
    ncwrite(file,'lat',[46;47]);
    nccreate(file,'time','Dimensions',{'time',numel(time)});
    ncwrite(file,'time',(0:numel(time)-1)');
    ncwriteatt(file,'time','units','days since 2000-01-01');
    nccreate(file,'tas','Dimensions',{'lon',2,'lat',2,'time',numel(time)});
    grid = repmat(reshape(values+3-k,1,1,[]),2,2,1);
    grid(:,2,:) = grid(:,2,:)+repmat(reshape(20*values,1,1,[]),2,1,1);
    ncwrite(file,'tas',grid);
end
diagnostics = makediagnostics(cfg);
overview = readtable(fullfile(folder,'overview','tas_diagnostics_summary.csv'),'VariableNamingRule','preserve');
lat_weights = cosd([46 47]);
lat_factor = (lat_weights(1)+21*lat_weights(2))/sum(lat_weights);
verifyEqual(testCase,overview{:,6},[2*lat_factor+2;2*lat_factor+1],...
    'AbsTol',1e-10);
verifyEqual(testCase,overview{:,7},[lat_factor;lat_factor],'AbsTol',1e-10);
verifyEqual(testCase,overview{:,6},diagnostics.summary_table.Domain_mean_yearly,'AbsTol',1e-10);
verifyFalse(testCase,any(contains(overview.Properties.VariableNames,'Observed')));
for name = {'ALT','SMA'}
    station = readtable(fullfile(folder,'individual_stations',...
        [name{1} '_tas_diagnostics_summary.csv']),'VariableNamingRule','preserve');
    verifyEqual(testCase,station.Dataset,{'Raw';'Bias-corrected'});
    verifyEqual(testCase,station.Station,repmat(name,2,1));
    verifyTrue(testCase,ismember(['AE trend (' char(176) 'C year^-1)'],station.Properties.VariableNames));
    verifyEqual(testCase,station{:,10},[1;1],'AbsTol',1e-10);
end
cfg.agg_method = 'sum';
cfg.clim_var_units = 'mm day^{-1}';
makediagnostics(cfg);
overview = readtable(fullfile(folder,'overview','tas_diagnostics_summary.csv'),'VariableNamingRule','preserve');
verifyTrue(testCase,ismember('Domain mean yearly (mm year^-1)',overview.Properties.VariableNames));
verifyTrue(testCase,ismember('Domain trend (mm year^-2)',overview.Properties.VariableNames));
station = readtable(fullfile(folder,'individual_stations','ALT_tas_diagnostics_summary.csv'),...
    'VariableNamingRule','preserve');
verifyTrue(testCase,ismember('MAE quantiles (mm day^-1)',station.Properties.VariableNames));
verifyEqual(testCase,station.('Observed mean yearly (mm year^-1)'),repmat(mean([366 730 1095]),2,1),'AbsTol',1e-10);
verifyEqual(testCase,overview{:,6},...
    [mean(lat_factor*[366 730 1095]+2*[366 365 365]);...
    mean(lat_factor*[366 730 1095]+[366 365 365])],'AbsTol',1e-10);
end
