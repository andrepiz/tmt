tmt_install()

% only global maps supported for shifting as for now

%% CERES

filepath_map = 'inputs\maps\displacement\ceres\Ceres_Dawn_FC_HAMO_DTM_DLR_Global_15ppd_Oct2016.tif';
filepath_map_shifted = 'inputs\maps\displacement\ceres\Ceres_Dawn_FC_HAMO_DTM_DLR_Global_15ppd_Oct2016_shifted.tif';

bit_depth = 16;
data = imread(filepath_map);
lon_shift = deg2rad(180);
lat_shift = 0;
data_new = lonlatshift(data, lon_shift, lat_shift);
tiffCorrect(filepath_map, filepath_map_shifted, data_new, bit_depth)