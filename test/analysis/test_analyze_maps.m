%% Read maps and extract statistics
clear summaryDEM summaryALBEDO

%% Moon - DEM
filepath_map = 'ldem_16.tif';
ref = 1737.4;

summaryDEM(1) = generate_map_statistics(filepath_map, ref);

%% Moon - ALBEDO
filepath_map = 'lroc_color_poles_16k.tif';
map = double(imread(filepath_map));
map = digital2analog(map, 1, 8, 1);
map = matop(map, 'gamma', 2.8);
map = matop(map, 'domain', [0.16, 0.4]);
ref = mean(map(:));

summaryALBEDO(1) = generate_map_statistics(map, ref);
summaryALBEDO(1).name = filepath_map;

%% Mercury - DEM
filepath_map = 'Mercury_Messenger_USGS_DEM_Global_2660m_v2.tif';
ref = 2439.4e3;

summaryDEM(2) = generate_map_statistics(filepath_map, ref);

%% Mercury - Albedo
% For this 8bit version, the original PDS tiles were reprojected into Simple
% Cylindrical and original band 1 reflectance values (I/F) were stretch to 
% 8bit (0 to 255) using min=0.0005 to a max=0.25
filepath_map = 'Mercury_MESSENGER_MDIS_Basemap_BDR_Mosaic_Global_2656m.tif';
map = double(imread(filepath_map));
map = digital2analog(map, 1, 8, 1);
map = matop(map, 'domain', [0.0005, 0.25]);
ref = mean(map(:));

summaryALBEDO(2) = generate_map_statistics(map, ref);
summaryALBEDO(2).name = filepath_map;

%% Vesta - DEM

filepath_map = 'vesta/Vesta_Dawn_HAMO_DTM_DLR_Global_48ppd.tif';
ref = 262700;
summaryDEM(3) = generate_map_statistics(filepath_map, ref);

%% Vesta - Albedo
filepath_map = 'vesta/VE_HAMO_00N_330E_CYL_raw_pizzetti2025.png';
map = double(imread(filepath_map));
map = digital2analog(map, 1, 8, 1);
map = matop(map, 'domain', [0.40, 0.62]);   % tuned with Dawn - RION. 0.12 is consistent with the bond bolometric albedo map limits difference
ref = mean(map(:));

summaryALBEDO(3) = generate_map_statistics(map, ref);
summaryALBEDO(3).name = filepath_map;

%% Ceres - DEM

filepath_map = 'ceres/Ceres_Dawn_FC_HAMO_DTM_DLR_Global_15ppd_Oct2016_shifted.tif';
ref = 470000;
summaryDEM(4) = generate_map_statistics(filepath_map, ref);

%% Ceres - Albedo
filepath_map = 'ceres/CE_HAMO_G_00N_180E_CYL_processed_pizzetti2025_v2.png';
map = double(imread(filepath_map));
map = digital2analog(map, 1, 8, 1);
map = matop(map, 'domain', [0.042, 1]);   % tuned with Dawn - RION. 0.12 is consistent with the bond bolometric albedo map limits difference
ref = mean(map(:));

summaryALBEDO(4) = generate_map_statistics(map, ref);
summaryALBEDO(4).name = filepath_map;

%% Phobos - DEM

filepath_map = 'Phobos_ME_HRSC_DEM_Global_2ppd.tif';
ref = 11100;
summaryDEM(5) = generate_map_statistics(filepath_map, ref);

%% Phobos - Albedo [TO CHECK]
filepath_map = 'phobos/Phobos_Viking_Mosaic_40ppd_DLRcontrol.tif';
map = double(imread(filepath_map));
map = digital2analog(map, 1, 8, 1);
map = matop(map, 'domain', [0.02 0.11]);   
% map = matop(map, 'mean', [0.0071]);    % Deimos photometric properties: Analysis of 20 years of  observations (2004-2024) by the Mars Express HRSC camera
ref = mean(map(:));

summaryALBEDO(5) = generate_map_statistics(map, ref);
summaryALBEDO(5).name = filepath_map;

%% Bennu - DEM

filepath_map = 'displacement/bennu/Bennu_v20_8k_pizzetti2026.tif';
ref = 0.25;
summaryDEM(6) = generate_map_statistics(filepath_map, ref);

%% Bennu - Albedo
filepath_map = 'albedo/bennu/Bennu_global_ShapeV20_GndControl_ROLOphase_ALBEDO_8bit_v6_cleaned_pizzetti2026.tif';
map = double(imread(filepath_map));
map = digital2analog(map, 1, 8, 1);
map = matop(map, 'domain', [0.02 0.07]);   
ref = mean(map(:));

summaryALBEDO(6) = generate_map_statistics(map, ref);
summaryALBEDO(6).name = filepath_map;

%%
function summary = generate_map_statistics(filepath_map, ref)

if ischar(filepath_map)
    summary.name = filepath_map;
    map = double(imread(filepath_map));
elseif isnumeric(filepath_map)
    summary.name = [];
    map = filepath_map;
end

map_mean = mean(map(:));
map_median = median(map(:));
map_std = std(map(:));
map_min = min(map(:));
map_max = max(map(:));

figure()
histogram(map(:), 'EdgeColor','none','Normalization','probability')
xline(map_mean, 'c')
xline(map_median, 'g')
xline(map_mean + map_std, 'r--')
xline(map_mean - map_std, 'r--')
xline(map_min, 'b--')
xline(map_max, 'b--')
legend('Map','Mean','Median','Mean + 1\sigma','Mean - 1\sigma','Min','Max')
% Summary table
stats = table(...
    {'Mean'; 'Median'; 'Std'; 'Min'; 'Max'}, ...
    [map_mean; map_median; map_std; map_min; map_max], ...
    1e2*[map_mean/ref; map_median/ref; map_std/ref; map_min/ref; map_max/ref], ...
    'VariableNames', {'Statistic', 'Absolute', 'Relative [% of ref]'}, ...
    'RowNames', {'Mean'; 'Median'; 'Std'; 'Min'; 'Max'});

% Display formatted
fprintf('\n=== Map Statistics ===\n');
disp(stats);
fprintf('=======================================\n');

summary.ref = ref;
summary.std = map_std/ref*1e2;
summary.min = map_min/ref*1e2;
summary.max = map_max/ref*1e2;

end