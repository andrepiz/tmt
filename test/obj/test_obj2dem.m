tmt_install()

filepath_obj = 'inputs/obj/bennu/Bennu_v20_200k.obj';
filepath_dem_prefix = 'inputs/maps/displacement/bennu/Bennu_v20_';
filepath_normal_prefix = 'inputs/maps/normal/bennu/Bennu_v20_';
R = 250e-3;
npMax = 1e7;
res_px = 2048*4*[1, 0.5];
fix_wrap_rows_cols = [6 4]; % 50 rows at poles, 4 columns at end of the map

% filepath_obj = 'inputs/obj/apophis/ApophisWithRock2.obj';
% filepath_dem_prefix = 'inputs/maps/displacement/apophis/Apophis_';
% filepath_normal_prefix = 'inputs/maps/normal/apophis/Apophis_';
% R = 170e-3;
% npMax = 5e5;
% res_px = 2048*1*[1, 0.5];
% fix_wrap_rows_cols = [0 0]; % 50 rows at poles, 4 columns at end of the map

%% Read OBJ
obj = loadawobj(filepath_obj);

X = obj.v(1, :);
Y = obj.v(2, :);
Z = obj.v(3, :);

ixs = round(linspace(1, length(X), min(length(X), npMax)));

figure()
scatter3(X(ixs), Y(ixs), Z(ixs), 10, Z(ixs), 'filled');  % Size=10, color by Z
xlabel('X'); ylabel('Y'); zlabel('Z'); grid on; axis equal;

%% Create DEM
[map, lon, lat, R] = obj2dem(X(ixs), Y(ixs), Z(ixs), res_px, R, 'scatteredInterpolant','linear', fix_wrap_rows_cols);

%% Save DEM
filepath_dem = fullfile(tmt_home, [filepath_dem_prefix, num2str(round(res_px(1)*1e-3)),'k', '_pizzetti2026.tif']);
map2tif(filepath_dem, single(map), 32);

%% Visualize DEM
figure()
subplot(1,2,1)
imagesc(map*1e3)
axis equal
xlim([1 res_px(1)])
ylim([1 res_px(2)])
colorbar
colormap('turbo')
hold on

map_shifted = circshift(circshift(map, res_px(2)/2, 1), res_px(1)/2, 2);
subplot(1,2,2)
imagesc(map_shifted*1e3)
axis equal
xlim([1 res_px(1)])
ylim([1 res_px(2)])
colorbar
colormap('turbo')
hold on

%% Create Normal
dem_scaling = 1;
nbit_map = 16;
dem_limits = [-pi, pi;
              -pi/2, pi/2];
frame_map = 'body';
flag_remove_outlier = true;
flag_parallel = true;
flag_plot = true;

filepath_normal = fullfile(tmt_home, [filepath_normal_prefix, num2str(round(res_px(1)*1e-3)),'k', '_NBM','_pizzetti2026.tif']);
[normal, rgb] = dem2normal(filepath_dem, filepath_normal, R, dem_scaling, dem_limits, frame_map, nbit_map, flag_remove_outlier, flag_parallel, flag_plot);

%% Verify alignment
% verify alignment by overlaying albedo map
map_albedo = imread('Bennu_global_ShapeV20_GndControl_ROLOphase_ALBEDO_8bit_v6.tif');
map_albedo_resized = imresize(map_albedo, size(map));

% Normalize for consistent display
dem_norm = mat2gray(map);  % Assumes dem is double; adjust if uint
albedo_norm = mat2gray(map_albedo_resized);


figure;
% Bottom axes: DEM
ax1 = axes;
imagesc(ax1, dem_norm, 'AlphaData', 1);
colormap(ax1,  flipud(gray));
%cb1 = colorbar(ax1, 'Location', 'southoutside');
%cb1.Label.String = 'DEM Height';

axis(ax1, 'equal');
xlim(ax1, [1 size(map,2)]);
ylim(ax1, [1 size(map,1)]);

% Top axes: Albedo overlay
ax2 = axes;
imagesc(ax2, albedo_norm, 'AlphaData', 0.4);
colormap(ax2, 'parula');
%cb2 = colorbar(ax2, 'Location', 'eastoutside');
%cb2.Label.String = 'Albedo';

axis(ax2, 'equal');
xlim(ax2, [1 size(map,2)]);
ylim(ax2, [1 size(map,1)]);

% Sync axes and hide top frame
linkaxes([ax1 ax2]);
ax2.Box = 'off';
ax2.XTick = []; ax2.YTick = [];
ax2.Color = 'none';  % Transparent background
title(ax1, 'DEM + Albedo Overlay (Zoom/Pan Synced)');