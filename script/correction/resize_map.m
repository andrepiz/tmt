tmt_install()

%% VESTA

filepath_map = 'inputs\maps\displacement\vesta\Vesta_Dawn_HAMO_DTM_DLR_Global_48ppd.tif';
filepath_map_resized = 'inputs\maps\displacement\vesta\Vesta_Dawn_HAMO_DTM_DLR_Global_6ppd.tif';

tiffResize(filepath_map, filepath_map_resized, 1/8)

%% CERES

filepath_map = 'inputs\maps\displacement\ceres\Ceres_Dawn_FC_HAMO_DTM_DLR_Global_60ppd_Oct2016.tif';
filepath_map_resized = 'inputs\maps\displacement\ceres\Ceres_Dawn_FC_HAMO_DTM_DLR_Global_15ppd_Oct2016.tif';

tiffResize(filepath_map, filepath_map_resized, 1/4)

%% ENCELADUS

filepath_map = 'inputs\maps\displacement\enceladus\Enceladus_Cassini_DEM_global_200m_schenk2024_cleaned_pizzetti2025.tif';
filepath_map_resized = 'inputs\maps\displacement\enceladus\Enceladus_Cassini_DEM_global_800m_schenk2024_cleaned_pizzetti2025.tif';

tiffResize(filepath_map, filepath_map_resized, 1/4)

%% EARTH RADIANCE

filepath_map = 'inputs\maps\radiance\earth\Earth-Night-40K.tif';
filepath_map_resized = 'inputs\maps\radiance\earth\Earth_Night_Global_75ppd_pizzetti2025.tif';
filepath_map_resized_singlechannel = 'inputs\maps\radiance\earth\Earth_Radiance_Global_75ppd_pizzetti2025.tif';

tiffResize(filepath_map, filepath_map_resized, 1/2)
imgTemp = imread(filepath_map_resized);
tiffCorrect(filepath_map_resized, filepath_map_resized_singlechannel, imgTemp(:, :, 1), 8, 1e-7)

%% MOON
filepath_map = 'inputs\maps\albedo\moon\apollo_metric\AMCAM_075084E1500NA.tif';
filepath_map_resized = 'inputs\maps\albedo\moon\apollo_metric\AMCAM_075084E1500NA_22k_pizzetti2025.tif';

tiffResize(filepath_map, filepath_map_resized, 1/2)