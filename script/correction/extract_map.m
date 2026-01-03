tmt_install()

%% GANYMEDE ALBEDO 

% Galileo SSI
% The camera was operated in eight filtered band passes 
% from 350-1100nm, the eight -position filter wheel consisted 
% of three broad-band filters: violet(404nm), green(559nm), and red(671nm)

filepath_map = 'inputs\maps\albedo\ganymede\Ganymede_Voyager_GalileoSSI_Global_ClrMosaic_1435m.tif';

wlmid_blue = 404e-9;
wlmid_green = 559e-9;
wlmid_red = 671e-9;

wlmin_blue = 350e-9;
wlmax_red = 1100e-9;

wlmax_blue = wlmid_blue + 0.5*(wlmid_green - wlmid_blue);
wlmax_green = wlmid_green + 0.5*(wlmid_red - wlmid_green);

wb_red = [wlmax_green, wlmax_red];
wb_green = [wlmax_blue, wlmax_green];
wb_blue = [wlmin_blue, wlmax_blue];

filepath_map_red = ['inputs\maps\albedo\ganymede\Ganymede_Voyager_GalileoSSI_', char(strjoin(string(wb_red*1e9),'_')),'_1435m_pizzetti2025.tif'];
filepath_map_green = ['inputs\maps\albedo\ganymede\Ganymede_Voyager_GalileoSSI_', char(strjoin(string(wb_green*1e9),'_')), '_1435m_pizzetti2025.tif'];
filepath_map_blue = ['inputs\maps\albedo\ganymede\Ganymede_Voyager_GalileoSSI_', char(strjoin(string(wb_blue*1e9),'_')), '_1435m_pizzetti2025.tif'];

map = imread(filepath_map);

tiffCorrect(filepath_map, filepath_map_red, map(:,:,1), 8);
tiffCorrect(filepath_map, filepath_map_green, map(:,:,2), 8);
tiffCorrect(filepath_map, filepath_map_blue, map(:,:,3), 8);

%% IO ALBEDO 

% Galileo SSI
% The camera was operated in eight filtered band passes 
% from 350-1100nm, the eight -position filter wheel consisted 
% of three broad-band filters: violet(404nm), green(559nm), and red(671nm)

filepath_map = 'inputs\maps\albedo\io\Io_GalileoSSI-Voyager_Global_Mosaic_ClrMerge_1km.tif';

wlmid_blue = 404e-9;
wlmid_green = 559e-9;
wlmid_red = 671e-9;

wlmin_blue = 350e-9;
wlmax_red = 1100e-9;

wlmax_blue = wlmid_blue + 0.5*(wlmid_green - wlmid_blue);
wlmax_green = wlmid_green + 0.5*(wlmid_red - wlmid_green);

wb_red = [wlmax_green, wlmax_red];
wb_green = [wlmax_blue, wlmax_green];
wb_blue = [wlmin_blue, wlmax_blue];

filepath_map_red = ['inputs\maps\albedo\io\Io_GalileoSSI-Voyager_', char(strjoin(string(wb_red*1e9),'_')), '_1km_pizzetti2025.tif'];
filepath_map_green = ['inputs\maps\albedo\io\Io_GalileoSSI-Voyager_', char(strjoin(string(wb_green*1e9),'_')), '_1km_pizzetti2025.tif'];
filepath_map_blue = ['inputs\maps\albedo\io\Io_GalileoSSI-Voyager_', char(strjoin(string(wb_blue*1e9),'_')), '_1km_pizzetti2025.tif'];

map = imread(filepath_map);

tiffCorrect(filepath_map, filepath_map_red, map(:,:,1), 8);
tiffCorrect(filepath_map, filepath_map_green, map(:,:,2), 8);
tiffCorrect(filepath_map, filepath_map_blue, map(:,:,3), 8);

