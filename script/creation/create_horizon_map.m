tmt_install()

flag_remove_outlier = true;
flag_plot = true;

%% MOON - GLOBAL
filepath_dem = 'inputs\maps\displacement\moon\ldem_16.tif';
Rbody = 1737.4e3;
dem_scaling = 1e3;
nbit_map = 32;
dem_limits = [-pi, pi;
              -pi/2, pi/2];

granularity = 1;            
spanmax = 'auto';% moon typical 8 degrees
tiling = 'auto';
flag_parallel = true;

filepath_map = 'inputs\maps\horizon\moon\Moon_LRO_LOLA_HM_Global_16ppd_pizzetti2025.tif';
tic
dem2horizon(filepath_dem, filepath_map, Rbody, dem_scaling, dem_limits, nbit_map, flag_remove_outlier, flag_parallel, flag_plot, granularity, spanmax, tiling);
toc

%% MOON - TILE

%--- resize (optional for memory issues)
filepath_dem_old = 'inputs\maps\displacement\moon\SLDEM2015_512_00N_30N_225_270.JP2';
filepath_dem_new = 'inputs\maps\displacement\moon\SLDEM2015_64_00N_30N_225_270.JP2';
resize_factor = 8;
I = imread(filepath_dem_old);
Iresized = imresize(double(I), 1/resize_factor,'bilinear');
imwrite(int16(Iresized), filepath_dem_new, 'Mode', 'lossless');
%----

Rbody = 1737.4e3;
dem_scaling = 0.5;
nbit_map = 32;
dem_limits = [deg2rad(225-360), deg2rad(270-360);
              0, deg2rad(30)];

filepath_map = 'inputs\maps\horizon\moon\SLDEM2015_64_00N_30N_225_270_HM_pizzetti2025.tif';

granularity = 1;            
%spanmax = 'auto';% moon typical 8 degrees
spanmax = deg2rad(2);% moon typical 8 degrees
tiling = 1;
flag_parallel = false;

tic
dem2horizon(filepath_dem_new, filepath_map, Rbody, dem_scaling, dem_limits, nbit_map, flag_remove_outlier, flag_parallel, flag_plot, granularity, spanmax, tiling);
toc