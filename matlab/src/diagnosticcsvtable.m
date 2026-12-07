% Add plain-text units for CSV export without changing internal metric
% names
function out = diagnosticcsvtable(input,cfg)

% Prepare native, yearly and trend units for the output table
out = input;
native = plainunits(formatunits(cfg.clim_var_units));
yearly = plainunits(yearlyunits(cfg.clim_var_units,cfg.agg_method));
trend = plainunits(trendunits(cfg.clim_var_units,cfg.agg_method));

% Select units for each metric, leaving identifier columns unchanged
names = out.Properties.VariableNames;
for i = 1:numel(names)
    name = names{i};
    if ismember(name,{'Variable','Station','Dataset'})
        continue
    elseif strcmp(name,'MAE_quantiles')
        units = native;
    elseif contains(lower(name),'trend') || contains(lower(name),'slope')
        units = trend;
    else
        units = yearly;
    end

    % Append the units to the human-readable heading
    display_name = strrep(name,'_',' ');
    display_name = strrep(display_name,'Theil Sen','Theil-Sen');
    names{i} = [display_name ' (' units ')'];
end
out.Properties.VariableNames = names;
end

% Convert plotting markup to plain text for CSV headings
function units = plainunits(units)

% Replace the degree symbol markup and strip exponent delimiters
units = strrep(units,'\circC',[char(176) 'C']);
units = erase(units,{'$','{','}'});
end
