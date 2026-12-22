%% Clear Workspace and Command Window


clc;
clear;

%% Load Data Sets

ssp_data = readtable("Input/ssp_basic_drivers_release_3.1_full.xlsx","Sheet","data","ReadVariableNames",true);

hdi_data = readtable('Input/HDI Projection Results.xlsx', 'ReadVariableNames', true);

urb_data = readtable('Input/SSP_urbanization_data.xlsx', 'ReadVariableNames', true);

san_2015_data = readtable('Input/access_to_sanitation_2015.xls', 'ReadVariableNames', true);

san_data = readtable('Input/access_to_sanitation.xlsx', 'ReadVariableNames', true);

gdp_2015_data = readtable('Input/2015_GDP.xlsx');

ww_data = readtable("Input/Country_WWpctr_FlowRate.txt","Delimiter",'tab');

clc;


%% Fix some Names

% Names from SSP Dataset

san_2015_data.Region(42) = {'Côte d''Ivoire'};
san_2015_data.Region(44) = {'Democratic Republic of the Congo'};
san_2015_data.Region(45) = {'Congo'};
san_2015_data.Region(68) = {'Egypt'};
san_2015_data.Region(87) = {'Gambia'};
san_2015_data.Region(113) = {'Iran'};
san_2015_data.Region(123) = {'Kyrgyzstan'};
san_2015_data.Region(127) = {'South Korea'};
san_2015_data.Region(130) = {'Laos'};
san_2015_data.Region(194) = {'North Korea'};
san_2015_data.Region(197) = {'Palestine'};
san_2015_data.Region(222) = {'Slovakia'};
san_2015_data.Region(228) = {'Syria'};
san_2015_data.Region(245) = {'Turkey'};
san_2015_data.Region(255) = {'Venezuela'};
san_2015_data.Region(263) = {'Yemen'};

hdi_data.Region(strcmp(hdi_data.Region,'Bolivia (Plurinational State of)')) = {'Bolivia'};
hdi_data.Region(strcmp(hdi_data.Region,'Cote d''Ivoire')) = {'Côte d''Ivoire'};
hdi_data.Region(strcmp(hdi_data.Region,'Czech Republic')) = {'Czechia'};
hdi_data.Region(strcmp(hdi_data.Region,'United Kingdom of Great Britain and Northern Ireland')) = {'United Kingdom'};
hdi_data.Region(strcmp(hdi_data.Region,'Iran (Islamic Republic of)')) = {'Iran'};
hdi_data.Region(strcmp(hdi_data.Region,'Republic of Korea')) = {'South Korea'};
hdi_data.Region(strcmp(hdi_data.Region,'Lao People''s Democratic Republic')) = {'Laos'};
hdi_data.Region(strcmp(hdi_data.Region,'Republic of Moldova')) = {'Moldova'};
hdi_data.Region(strcmp(hdi_data.Region,'The former Yugoslav Republic of Macedonia')) = {'North Macedonia'};
hdi_data.Region(strcmp(hdi_data.Region,'Swaziland')) = {'Eswatini'};
hdi_data.Region(strcmp(hdi_data.Region,'Syrian Arab Republic')) = {'Syria'};
hdi_data.Region(strcmp(hdi_data.Region,'United Republic of Tanzania')) = {'Tanzania'};
hdi_data.Region(strcmp(hdi_data.Region,'United States of America')) = {'United States'};
hdi_data.Region(strcmp(hdi_data.Region,'Venezuela (Bolivarian Republic of)')) = {'Venezuela'};

ww_data.Country(4) = {'Samoa'};
ww_data.Country(24) = {'Bolivia'};
ww_data.Country(45) = {'Democratic Republic of the Congo'};
ww_data.Country(46) = {'Congo'};
ww_data.Country(48) = {'Côte d''Ivoire'};
ww_data.Country(51) = {'Curaçao'};
ww_data.Country(53) = {'Czechia'};
ww_data.Country(85) = {'Hong Kong'};
ww_data.Country(90) = {'Iran'};
ww_data.Country(102) = {'North Korea'};
ww_data.Country(103) = {'South Korea'};
ww_data.Country(106) = {'Laos'};
ww_data.Country(115) = {'Macao'};
ww_data.Country(116) = {'North Macedonia'};
ww_data.Country(127) = {'Micronesia'};
ww_data.Country(180) = {'Saint Lucia'};
ww_data.Country(181) = {'Saint Vincent and the Grenadines'};
ww_data.Country(187) = {'Syria'};
ww_data.Country(188) = {'Taiwan'};
ww_data.Country(209) = {'Venezuela'};

urb_data.Region(strcmp(urb_data.Region,'C?te d''Ivoire')) = {'Côte d''Ivoire'};

%% Create Data Table to Store Everything Needed for Multiple Regression

data = table;

data.Region     = ww_data.Country;
data.Production = ww_data.WWp_million_m3_yr;
data.Collection = (ww_data.WWc_million_m3_yr./ww_data.WWp_million_m3_yr)*100;
data.Treatment  = (ww_data.WWt_million_m3_yr./ww_data.WWp_million_m3_yr)*100;
data.gdp = zeros(size(data.Region,1),1);
data.hdi = zeros(size(data.Region,1),1);
data.pop = zeros(size(data.Region,1),1);
data.san = zeros(size(data.Region,1),1);
data.urb = zeros(size(data.Region,1),1);

for i = 1:size(data.Region,1);
    
    region = data.Region{i};

    id_gdp = strcmp(gdp_2015_data.Country,region);
    id_hdi = strcmp(hdi_data.Region,region) & strcmp(hdi_data.Metric,'HDI');
    id_pop = strcmp(ssp_data.Region,region) & strcmp(ssp_data.Model,'IIASA-WiC POP 2023') & strcmp(ssp_data.Variable,'Population') & strcmp(ssp_data.Scenario,'Historical Reference');
    id_san = strcmp(san_2015_data.Region,region);
    id_urb = strcmp(urb_data.Region,region) & strcmp(urb_data.Model,'CDM Urbanization 2024') & strcmp(urb_data.Scenario,'Historical Reference');

    flag = 'All Data Found ';

    if sum(id_gdp) == 1
    data.gdp(i) = gdp_2015_data{id_gdp,{'GDP'}};
    else
    data.gdp(i) = NaN;
    flag = 'Data Missing --';
    end

    if sum(id_hdi) == 5    
    data.hdi(i) = mean(hdi_data{id_hdi,{'x2015'}});
    else
    data.hdi(i) = NaN;
    flag = 'Data Missing --';
    end
    
    if sum(id_pop) == 1
    data.pop(i) = ssp_data{id_pop,{'x2015'}};
    else
    data.pop(i) = NaN;
    flag = 'Data Missing --';
    end

    if sum(id_san) == 1
    data.san(i) = san_2015_data{id_san,{'x2015'}};
    else
    data.san(i) = NaN;
    flag = 'Data Missing --';
    end

    if sum(id_urb) == 1
    data.urb(i) = urb_data{id_urb,{'x2015'}}; %str2double(cell2mat(urb_data{id_urb,{'x2015'}}));
    else
    data.urb(i) = NaN;
    flag = 'Data Missing --';
    end

    disp(['Region ',num2str(i),' Complete ----',flag,'---- ',region])

end

numericData = data{:, 2:end};  % assumes col 1 is names, rest are numbers

% Find rows with any NaNs across numeric columns
rowsWithNaN = any(isnan(numericData), 2);

% Remove those rows from the table
data(rowsWithNaN, :) = [];

data.log_Production = log10(data.Production);
data.log_gdp_pc = log10(data.gdp./(data.pop*(10^6)));
data.log_pop = log10(data.pop);

%% Multiple Linear Regression
clc;
mdl_1 = fitlm(data, 'log_Production ~ log_gdp_pc + log_pop + san');  % Replace with your actual variable names + san

B = mdl_1.Coefficients.Estimate;  % Includes intercept and slopes

data.log_production_result = predict(mdl_1, data);

data.log_production_result_2 = log10(((10.^data.log_production_result)*(10^6))./(data.pop*(10^6)));

mdl_2 = fitlm(data, 'Collection ~ log_production_result_2 + hdi + urb');  % Replace with your actual variable names

data.collection_result = predict(mdl_2, data);

mdl_3 = fitlm(data, 'Treatment ~  log_gdp_pc + collection_result');  % Replace with your actual variable names collection_result log_gdp_pc

data.treatment_result = predict(mdl_3, data);

% store regression model results
% writetable(mdl_1.Coefficients,['Results/prdn_mdl_results.xlsx'])
% writetable(mdl_2.Coefficients,['Results/clcn_mdl_results.xlsx'])
% writetable(mdl_3.Coefficients,['Results/trtm_mdl_results.xlsx'])

%% Meta

sum((10^6)*(10.^(data.log_production_result)))

sum(((10^6)*(10.^(data.log_production_result))).*(data.collection_result.*0.01))

sum(((10^6)*(10.^(data.log_production_result))).*(data.treatment_result.*0.01))

%% Locate GDP Data for Forecast

idx_years = {'x2025','x2030','x2035','x2040','x2045','x2050','x2055','x2060','x2065','x2070','x2075','x2080','x2085','x2090','x2095','x2100'};
idx_region = {'Region'};

idx_gdp_A = strcmp(ssp_data.Model,'IIASA GDP 2023');
idx_gdp_C = strcmp(ssp_data.Variable,'GDP|PPP');
idx_gdp_SSP_1 = strcmp(ssp_data.Scenario,'SSP1');
idx_gdp_SSP_2 = strcmp(ssp_data.Scenario,'SSP2');
idx_gdp_SSP_3 = strcmp(ssp_data.Scenario,'SSP3');
idx_gdp_SSP_4 = strcmp(ssp_data.Scenario,'SSP4');
idx_gdp_SSP_5 = strcmp(ssp_data.Scenario,'SSP5');

idx_gdp_SSPs = [idx_gdp_SSP_1,idx_gdp_SSP_2,idx_gdp_SSP_3,idx_gdp_SSP_4,idx_gdp_SSP_5];

%% Locate Population Data for Forecast

idx_years = {'x2025','x2030','x2035','x2040','x2045','x2050','x2055','x2060','x2065','x2070','x2075','x2080','x2085','x2090','x2095','x2100'};
idx_region = {'Region'};

idx_pop_A = strcmp(ssp_data.Model,'IIASA-WiC POP 2023');
idx_pop_C = strcmp(ssp_data.Variable,'Population');
idx_pop_SSP_1 = strcmp(ssp_data.Scenario,'SSP1');
idx_pop_SSP_2 = strcmp(ssp_data.Scenario,'SSP2');
idx_pop_SSP_3 = strcmp(ssp_data.Scenario,'SSP3');
idx_pop_SSP_4 = strcmp(ssp_data.Scenario,'SSP4');
idx_pop_SSP_5 = strcmp(ssp_data.Scenario,'SSP5');

idx_pop_SSPs = [idx_pop_SSP_1,idx_pop_SSP_2,idx_pop_SSP_3,idx_pop_SSP_4,idx_pop_SSP_5];

%% Locate Sanitation Data for Forecast

idx_years = {'x2025','x2030','x2035','x2040','x2045','x2050','x2055','x2060','x2065','x2070','x2075','x2080','x2085','x2090','x2095','x2100'};
idx_region = {'Region'};

idx_san_SSP_1 = san_data.SSP == 1;
idx_san_SSP_2 = san_data.SSP == 2;
idx_san_SSP_3 = san_data.SSP == 3;
idx_san_SSP_4 = san_data.SSP == 4;
idx_san_SSP_5 = san_data.SSP == 5;

idx_san_SSPs = [idx_san_SSP_1,idx_san_SSP_2,idx_san_SSP_3,idx_san_SSP_4,idx_san_SSP_5];

%% Locate Urbanization Data for Forecast

idx_years = {'x2025','x2030','x2035','x2040','x2045','x2050','x2055','x2060','x2065','x2070','x2075','x2080','x2085','x2090','x2095','x2100'};
idx_region = {'Region'};

idx_urb_A = strcmp(urb_data.Model,'NCAR 2013');

idx_urb_SSP_1 = strcmp(urb_data.Scenario,'SSP1 (2013) (version: 1)');
idx_urb_SSP_2 = strcmp(urb_data.Scenario,'SSP2 (2013) (version: 1)');
idx_urb_SSP_3 = strcmp(urb_data.Scenario,'SSP3 (2013) (version: 1)');
idx_urb_SSP_4 = strcmp(urb_data.Scenario,'SSP4 (2013) (version: 1)');
idx_urb_SSP_5 = strcmp(urb_data.Scenario,'SSP5 (2013) (version: 1)');

idx_urb_SSPs = [idx_urb_SSP_1,idx_urb_SSP_2,idx_urb_SSP_3,idx_urb_SSP_4,idx_urb_SSP_5];

%% Locate HDI Data for Forecast

idx_region = {'Region'};

idx_hdi_A = strcmp(hdi_data.Metric,'HDI');

idx_hdi_SSP_1 = hdi_data.SSP == 1;
idx_hdi_SSP_2 = hdi_data.SSP == 2;
idx_hdi_SSP_3 = hdi_data.SSP == 3;
idx_hdi_SSP_4 = hdi_data.SSP == 4;
idx_hdi_SSP_5 = hdi_data.SSP == 5;

idx_hdi_SSPs = [idx_hdi_SSP_1,idx_hdi_SSP_2,idx_hdi_SSP_3,idx_hdi_SSP_4,idx_hdi_SSP_5];

%% Run Forecast for Future Years

year_range = {'x2025','x2030','x2035','x2040','x2045','x2050','x2055','x2060','x2065','x2070','x2075','x2080','x2085','x2090','x2095','x2100'};
ssp_range = {'SSP1','SSP2','SSP3','SSP4','SSP5'};

forecast.prdn = table;
forecast.clcn = table;
forecast.trtm = table;

for ssp = 1:5;

% forecasts for each SSP

gdp_forecast = ssp_data([idx_gdp_A & idx_gdp_C & idx_gdp_SSPs(:,ssp)],[{'Region'},year_range]); % billions of USD per country per year
gdp_forecast{:,2:end} = gdp_forecast{:,2:end}*(10^9); % USD per country per year

pop_forecast = ssp_data([idx_pop_A & idx_pop_C & idx_pop_SSPs(:,ssp)],[{'Region'},year_range]); % millions of people

urb_forecast_for_int = urb_data([idx_urb_A & idx_urb_SSPs(:,ssp)],[{'Region'},{'x2020'},{'x2030','x2040','x2050','x2060','x2070','x2080','x2090','x2100'}]); 
urb_forecast = urb_data([idx_urb_A & idx_urb_SSPs(:,ssp)],[{'Region'},{'x2020'},year_range]);% percent

    for ii  = 1: numel(urb_forecast_for_int.Region);
        knowns_y = urb_forecast_for_int{ii,2:end};
        knowns_x = linspace(2020,2100,9);
        unknowns_x = linspace(2025,2095,8);
        unkwnons_y = interp1(knowns_x,knowns_y,unknowns_x);
        idx_intrp = [false false true false true false true false true false true false true false true false true false];
        urb_forecast{ii,idx_intrp} = unkwnons_y;
            % for jj = 1:numel(unkwnons_y)
            %     urb_forecast{ii,(jj*2)+1} = unkwnons_y(jj)
            % end
    end


hdi_forecast = hdi_data([idx_hdi_A & idx_hdi_SSPs(:,ssp)],[{'Region'},year_range]); % dimensionless

san_forecast = san_data(idx_san_SSPs(:,ssp),[{'Region'},year_range]);

    for year = 1:numel(year_range);

        temp_data = table;
        
        temp_data.Region = ww_data.Country;
        temp_data.gdp = zeros(size(temp_data.Region,1),1);
        temp_data.hdi = zeros(size(temp_data.Region,1),1);
        temp_data.pop = zeros(size(temp_data.Region,1),1);
        temp_data.san = zeros(size(temp_data.Region,1),1);
        temp_data.urb = zeros(size(temp_data.Region,1),1);
        
        for i = 1:size(temp_data.Region,1);
            
            region = temp_data.Region{i};
        
            id_gdp = strcmp(gdp_forecast.Region,region);
            id_hdi = strcmp(hdi_forecast.Region,region);
            id_pop = strcmp(pop_forecast.Region,region); 
            id_san = strcmp(san_forecast.Region,region);
            id_urb = strcmp(urb_forecast.Region,region);
        
            flag = 'All Data Found ';
        
            if sum(id_gdp) == 1
            temp_data.gdp(i) = gdp_forecast{id_gdp,year_range(year)};
            else
            temp_data.gdp(i) = NaN;
            flag = 'Data Missing --';
            end
        
            if sum(id_hdi) == 1    
            temp_data.hdi(i) = hdi_forecast{id_hdi,year_range(year)};
            else
            temp_data.hdi(i) = NaN;
            flag = 'Data Missing --';
            end
            
            if sum(id_pop) == 1
            temp_data.pop(i) = pop_forecast{id_pop,year_range(year)};
            else
            temp_data.pop(i) = NaN;
            flag = 'Data Missing --';
            end
        
            if sum(id_san) == 1
            temp_data.san(i) = san_forecast{id_san,year_range(year)};
            else
            temp_data.san(i) = NaN;
            flag = 'Data Missing --';
            end
        
            if sum(id_urb) == 1
            temp_data.urb(i) = urb_forecast{id_urb,year_range(year)};
            else
            temp_data.urb(i) = NaN;
            flag = 'Data Missing --';
            end
        
            % disp(['Region ',num2str(i),' Complete ----',flag,'---- ',region])
        
        end
        
        
   

        numericData = temp_data{:, 2:end};  % assumes col 1 is names, rest are numbers
        
        % Find rows with any NaNs across numeric columns
        rowsWithNaN = any(isnan(numericData), 2);
        
        % Remove those rows from the table
        temp_data(rowsWithNaN, :) = [];
        
        temp_data.log_gdp_pc = log10(temp_data.gdp./(temp_data.pop*(10^6)));
        temp_data.log_pop = log10(temp_data.pop);

        disp(['Complete data found for ',num2str(size(temp_data,1)),' Regions --- Year: ',cell2mat(year_range(year)),' --- SSP: ',num2str(ssp),' ---'])

        % run regression

        temp_data.log_production_result = predict(mdl_1, temp_data);
        
        temp_data.log_production_result_2 = log10(((10.^temp_data.log_production_result)*(10^6))./(temp_data.pop*(10^6)));
        
        temp_data.collection_result = predict(mdl_2, temp_data);
        
        temp_data.treatment_result = predict(mdl_3, temp_data);

        temp_data.treatment_result(temp_data.treatment_result<0) = 0;
        temp_data.collection_result(temp_data.treatment_result<0) = 0;

        if year == 1;
        clear temp_result_prdn temp_result_clcn temp_result_trtm
        temp_result_prdn = table;
        temp_result_clcn = table;
        temp_result_trtm = table;
        temp_result_prdn.Region = temp_data.Region;
        temp_result_prdn.SSP = repmat(ssp_range(ssp), height(temp_result_prdn), 1);
        temp_result_clcn.Region = temp_data.Region;
        temp_result_clcn.SSP = repmat(ssp_range(ssp), height(temp_result_clcn), 1);
        temp_result_trtm.Region = temp_data.Region;
        temp_result_trtm.SSP = repmat(ssp_range(ssp), height(temp_result_trtm), 1);
        end

        temp_result_prdn.(cell2mat(year_range(year))) = (10^6)*(10.^(temp_data.log_production_result));
        temp_result_clcn.(cell2mat(year_range(year))) = ((10^6)*(10.^(temp_data.log_production_result))).*(temp_data.collection_result.*0.01);
        temp_result_trtm.(cell2mat(year_range(year))) = ((10^6)*(10.^(temp_data.log_production_result))).*(temp_data.treatment_result.*0.01);

    end

if ssp == 1;
clear forecast
forecast.prdn = temp_result_prdn;
forecast.clcn = temp_result_clcn;
forecast.trtm = temp_result_trtm;
else
forecast.prdn = [forecast.prdn;temp_result_prdn];
forecast.clcn = [forecast.clcn;temp_result_clcn];
forecast.trtm = [forecast.trtm;temp_result_trtm];
end

end


%% Build Final Results Files

clc
clearvars -except forecast data
clear R

writetable(data,['Results/regression_inputs.xlsx'])

prdn = forecast.prdn;
clcn = forecast.clcn;
trtm = forecast.trtm;

columns = ["Forecast Type", "SSP", "Units", "2025", "2030", "2035", "2040", "2045", "2050", "2055", "2060", "2065", "2070", "2075", "2080", "2085", "2090", "2095", "2100"];
var_types = ["string", "string", "string", "double", "double", "double", "double", "double", "double", "double", "double", "double", "double", "double", "double", "double", "double", "double", "double"];

R = table('Size', [0, length(columns)],'VariableTypes', var_types,'VariableNames', columns);

R(end+1, :) = [{"Production", "SSP1", "m3 yr-1"},num2cell(sum(prdn{strcmp(prdn.SSP,'SSP1'),3:end}))];
R(end+1, :) = [{"Production", "SSP2", "m3 yr-1"},num2cell(sum(prdn{strcmp(prdn.SSP,'SSP2'),3:end}))];
R(end+1, :) = [{"Production", "SSP3", "m3 yr-1"},num2cell(sum(prdn{strcmp(prdn.SSP,'SSP3'),3:end}))];
R(end+1, :) = [{"Production", "SSP4", "m3 yr-1"},num2cell(sum(prdn{strcmp(prdn.SSP,'SSP4'),3:end}))];
R(end+1, :) = [{"Production", "SSP5", "m3 yr-1"},num2cell(sum(prdn{strcmp(prdn.SSP,'SSP5'),3:end}))];

R(end+1, :) = [{"Collection", "SSP1", "m3 yr-1"},num2cell(sum(clcn{strcmp(clcn.SSP,'SSP1'),3:end}))];
R(end+1, :) = [{"Collection", "SSP2", "m3 yr-1"},num2cell(sum(clcn{strcmp(clcn.SSP,'SSP2'),3:end}))];
R(end+1, :) = [{"Collection", "SSP3", "m3 yr-1"},num2cell(sum(clcn{strcmp(clcn.SSP,'SSP3'),3:end}))];
R(end+1, :) = [{"Collection", "SSP4", "m3 yr-1"},num2cell(sum(clcn{strcmp(clcn.SSP,'SSP4'),3:end}))];
R(end+1, :) = [{"Collection", "SSP5", "m3 yr-1"},num2cell(sum(clcn{strcmp(clcn.SSP,'SSP5'),3:end}))];

R(end+1, :) = [{"Treatment", "SSP1", "m3 yr-1"},num2cell(sum(trtm{strcmp(trtm.SSP,'SSP1'),3:end}))];
R(end+1, :) = [{"Treatment", "SSP2", "m3 yr-1"},num2cell(sum(trtm{strcmp(trtm.SSP,'SSP2'),3:end}))];
R(end+1, :) = [{"Treatment", "SSP3", "m3 yr-1"},num2cell(sum(trtm{strcmp(trtm.SSP,'SSP3'),3:end}))];
R(end+1, :) = [{"Treatment", "SSP4", "m3 yr-1"},num2cell(sum(trtm{strcmp(trtm.SSP,'SSP4'),3:end}))];
R(end+1, :) = [{"Treatment", "SSP5", "m3 yr-1"},num2cell(sum(trtm{strcmp(trtm.SSP,'SSP5'),3:end}))];

outFile = 'Results/global_wastewater_forecasting_results.xlsx';

if isfile(outFile), delete(outFile); end   

writetable(R,     outFile,  'Sheet', 'results_m3_yr');