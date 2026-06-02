tmt_install()

%% MOON LROC CGI
filepath_map = 'inputs\maps\albedo\moon\lroc_cgi\lroc_color_poles.tif';
filepath_map_cleaned = 'inputs\maps\albedo\moon\lroc_cgi_processed\lroc_color_poles_processed.tif';

map = imread(filepath_map);
map = map(:,:,[1:3]);   % removing transparency channel

tiffCorrect(filepath_map, filepath_map_cleaned, map, 8);

%% ENCELADUS DEM - SCHENK

filepath_map = 'inputs\maps\displacement\enceladus\Enceladus_Cassini_DEM_global_200m_schenk2024.tif';
filepath_map_cleaned = [filepath_map(1:end-4),'_cleaned_pizzetti2025.tif'];

map = imread(filepath_map);
%There are first rows and columns with e41 values
map(:, 1) = map(:, 2);
map(1, :) = map(2, :);

tiffCorrect(filepath_map, filepath_map_cleaned, map, 32);

%% ENCELADUS ALBEDO - SCHENK

filepath_map = 'inputs\maps\albedo\enceladus\Enceladus_Cassini_mosaic_global_100m_schenk2024.tif';
filepath_map_cleaned = [filepath_map(1:end-4),'_cleaned_pizzetti2025.tif'];

map = imread(filepath_map);

%There are first and last rows with -e38 values
map(1, :) = map(2, :);
map(end, :) = map(end-1, :);

tiffCorrect(filepath_map, filepath_map_cleaned, map, 32);

%% MOON APOLLO METRIC
filepath_map = 'inputs\maps\albedo\moon\apollo_metric\AMCAM_075084E1500NA_22k_pizzetti2025.tif';
filepath_map_cleaned = 'inputs\maps\albedo\moon\apollo_metric\AMCAM_075084E1500NA_22k_cleaned_pizzetti2025.tif';

map = imread(filepath_map);

%There are some missing zones (0). We substitute all the pixels under a 
% given DN level with the low-resolution map 
map = replaceImageMissingData(map, 100, 64, 8);

tiffCorrect(filepath_map, filepath_map_cleaned, uint8(map), 8);

%% BENNU
filepath_map = 'inputs\maps\albedo\bennu\Bennu_global_ShapeV20_GndControl_ROLOphase_ALBEDO_8bit_v6.tif';
filepath_map_cleaned = 'inputs\maps\albedo\Bennu_global_ShapeV20_GndControl_ROLOphase_ALBEDO_8bit_v6_cleaned_pizzetti2026.tif';

map = imread(filepath_map);

map(map==0) = mean(map(map>0));

tiffCorrect(filepath_map, filepath_map_cleaned, uint8(map), 8);