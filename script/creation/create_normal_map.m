tmt_install()

flag_remove_outlier = true;
flag_parallel = true;
flag_plot = true;

%% MOON - GLOBAL
filepath_dem = 'inputs\maps\displacement\moon\ldem_4.tif';
Rbody = 1737.4e3;
dem_scaling = 1e3;
nbit_map = 32;
dem_limits = [-pi, pi;
              -pi/2, pi/2];

filepath_map = 'inputs\maps\normal\moon\Moon_LRO_LOLA_NBM_Global_4ppd_pizzetti2025_temp.tif';
frame_map = 'body';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);

% filepath_map = 'inputs\maps\normal\moon\Moon_LRO_LOLA_NLM_Global_4ppd_pizzetti2025.tif';
% frame_map = 'local';
% dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);


%% MOON - TILE

%--- resize (optional for memory issues)
filepath_dem_old = 'inputs\maps\displacement\moon\SLDEM2015_512_00N_30N_045_090.JP2';
filepath_dem_new = 'inputs\maps\displacement\moon\SLDEM2015_64_00N_30N_045_090.JP2';
resize_factor = 8;
I = imread(filepath_dem_old);
Iresized = imresize(double(I), 1/resize_factor,'bilinear');
imwrite(int16(Iresized), filepath_dem_new, 'Mode', 'lossless');
%----

Rbody = 1737.4e3;
dem_scaling = 0.5;
nbit_map = 32;
dem_limits = [deg2rad(45), deg2rad(90);
              0, deg2rad(30)];
fitting_error_threshold = 1e-7;     % set low to always use mean normal as fitting algorithm

filepath_map = 'inputs\maps\normal\moon\SLDEM2015_128_00N_30N_045_090_NBM_pizzetti2025.tif';
frame_map = 'body';
dem2normal(filepath_dem_new, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot, fitting_error_threshold);

% filepath_map = 'inputs\maps\normal\moon\SLDEM2015_32_00N_30N_225_270_NLM_pizzetti2025.tif';
% frame_map = 'local';
% dem2normal(filepath_dem_new, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot, fitting_error_threshold);


%% CERES
%https://astrogeology.usgs.gov/search/map/ceres_dawn_fc2_hamo_global_dtm_137m
% The DTMs are formatted as images where the DN values give the height in meters 
% above a reference sphere of 470000.0m (Preusker et al., 2016).

filepath_dem = 'inputs\maps\displacement\ceres\Ceres_Dawn_FC_HAMO_DTM_DLR_Global_15ppd_Oct2016_shifted.tif';
Rbody = 470e3;
dem_scaling = 1;
nbit_map = 16;
dem_limits = [-pi, pi;
              -pi/2, pi/2];

filepath_map = 'inputs\maps\normal\ceres\Ceres_Dawn_FC_HAMO_NBM_Global_15ppd_shifted_pizzetti2025.tif';
frame_map = 'body';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);

filepath_map = 'inputs\maps\normal\ceres\Ceres_Dawn_FC_HAMO_NLM_Global_15ppd_shifted_pizzetti2025.tif';
frame_map = 'local';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);

%% ENCELADUS
%https://astrogeology.usgs.gov/search/map/enceladus-cassini-global-dem-200m-schenk
%The bundle adjustment solved for both the location (in map coordinates) and radius 
%of each control point, using the updated triaxial shape of Thomas et al. (2016)
%as a starting reference (a = 256.2 ± 0.3, b = 251.4 ± 0.2, c = 248.6 ± 0.2 km, 
%where the uncertainties are 2σ). We also use the final 2020 Cassini trajectory 
%kernels from NAIF, including spacecraft position and planetary definition kernels. 
%Our derived maps are shown as elevations relative to this ellipsoidal reference shape.

filepath_dem = 'inputs\maps\displacement\enceladus\Enceladus_Cassini_DEM_global_800m_schenk2024_cleaned_pizzetti2025.tif';
Rbody = [256.2, 251.4, 248.6]*1e3;
dem_scaling = 1e3;
nbit_map = 32;

filepath_map = 'inputs\maps\normal\enceladus\Enceladus_Cassini_NBM_Global_800m_pizzetti2025.tif';
frame_map = 'body';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);

filepath_map = 'inputs\maps\normal\enceladus\Enceladus_Cassini_NLM_Global_800m_pizzetti2025.tif';
frame_map = 'local';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);

%% VESTA
%https://astrogeology.usgs.gov/search/map/vesta_dawn_fc_hamo_global_dtm_93m
%The value are in radii given in meters with an +-8 meter mean intersection error.
filepath_dem = 'inputs\maps\displacement\vesta\Vesta_Dawn_HAMO_DTM_DLR_Global_12ppd.tif';
Rbody = 0;
dem_scaling = 1;
nbit_map = 16;

filepath_map = 'inputs\maps\normal\vesta\Vesta_Dawn_HAMO_NBM_Global_12ppd_pizzetti2025.tif';
frame_map = 'body';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, false, false, true, true);

filepath_map = 'inputs\maps\normal\vesta\Vesta_Dawn_HAMO_NLM_Global_12ppd_pizzetti2025.tif';
frame_map = 'local';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, false, false, true, true);

%% PHOBOS
%https://astrogeology.usgs.gov/search/map/phobos_mars_express_hrsc_dem_global_100m
%a= 13.00 km, b= 11.39 km and c= 9.07 km
filepath_dem = 'inputs\maps\displacement\phobos\Phobos_ME_HRSC_DEM_Global_2ppd.tif';
Rbody = [13, 11.39, 9.07]*1e3;
dem_scaling = 1;
nbit_map = 16;

filepath_map = 'inputs\maps\normal\phobos\Phobos_ME_HRSC_NBM_Global_2ppd_pizzetti2025.tif';
frame_map = 'body';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);

filepath_map = 'inputs\maps\normal\phobos\Phobos_ME_HRSC_NLM_Global_2ppd_pizzetti2025.tif';
frame_map = 'local';
dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);

%% BENNU
filepath_dem = 'inputs\maps\displacement\bennu\Bennu_v20_2k_pizzetti2026.tif';
Rbody = 250;
dem_scaling = 1e3;
nbit_map = 16;
dem_limits = [-pi, pi;
              -pi/2, pi/2];

filepath_map = 'inputs\maps\normal\bennu\Bennu_v20_2k_NBM_pizzetti2026.tif';
frame_map = 'body';
[normal, rgb] = dem2normal(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);