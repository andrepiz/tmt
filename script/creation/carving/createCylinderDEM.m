tmt_install()

frame = 'body';
shape = 'cylinder';
ppd = 4;
np = 100;

lon_lims = [-pi, pi];
lat_lims = [-pi/4, pi/4];

%% Cylinder Analytical DEM

fun_frontup2displ = @(lon, lat, lon_min, lon_max, lat_lim, R) -R.*(1 - cos(lat_lim)./cos(lat)).*((lon >= lon_min & lon <= lon_max) & lat <= lat_lim & lat >= 0);
fun_frontbottom2displ = @(lon, lat, lon_min, lon_max, lat_lim, R) -R.*(1 - cos(lat_lim)./cos(lat)).*((lon >= lon_min & lon <= lon_max) & lat >= lat_lim  & lat <= 0);
fun_rearup2displ = @(lon, lat, lon_min, lon_max, lat_lim, R) -R.*(1 - cos(lat_lim)./cos(lat)).*((lon <= lon_min | lon >= lon_max) & lat <= lat_lim & lat >= 0);
fun_rearbottom2displ = @(lon, lat, lon_min, lon_max, lat_lim, R) -R.*(1 - cos(lat_lim)./cos(lat)).*((lon <= lon_min | lon >= lon_max) & lat >= lat_lim & lat <= 0) ;
fun_latmin2displ = @(lat, lat_min, R) -R*(1 - cos(pi/2-abs(lat_min))./cos(pi/2-abs(lat))).*(lat <= lat_min & lat <= 0);
fun_latmax2displ = @(lat, lat_max, R) -R*(1 - cos(pi/2-lat_max)./cos(pi/2-lat)).*(lat >= lat_max & lat >= 0);

%% Create dem

ngrid = ppd*180;
hlonlat = pi/ngrid;
lon_vec = -pi + hlonlat/2:hlonlat:pi-hlonlat/2;
lat_vec = -pi/2 + hlonlat/2:hlonlat:pi/2-hlonlat/2;
[lonGrid, latGrid] = meshgrid(lon_vec, lat_vec);

dem = zeros(ngrid, 2*ngrid);
for ilon = 1:2*ngrid
    for ilat = 1:ngrid
        displ = fun_frontup2displ(lonGrid(ilat, ilon), latGrid(ilat, ilon), lon_lims(1), lon_lims(2), lat_lims(2), 1) + ...
                fun_rearup2displ(lonGrid(ilat, ilon), latGrid(ilat, ilon), lon_lims(1), lon_lims(2), lat_lims(2), 1) + ...
                fun_frontbottom2displ(lonGrid(ilat, ilon), latGrid(ilat, ilon), lon_lims(1), lon_lims(2), lat_lims(1), 1) + ...
                fun_rearbottom2displ(lonGrid(ilat, ilon), latGrid(ilat, ilon), lon_lims(1), lon_lims(2), lat_lims(1), 1) + ...
                fun_latmin2displ(latGrid(ilat, ilon), lat_lims(1), 1) + ...
                fun_latmax2displ(latGrid(ilat, ilon), lat_lims(2), 1);
        dem(ngrid - ilat + 1, ilon) = displ;
    end
end

figure()
axes = gca();
imagesc(axes, rad2deg(lon_vec), rad2deg(lat_vec), dem)
axes.YDir = 'normal';

%% Create Maps


filename_displacement = [shape,'_displacement_',num2str(ppd),'.tif'];
filename_normal = [shape,'_normal_', frame,'_',num2str(ppd),'.tif'];

map2tif(filename_displacement, single(dem), 32);
dem2normal(filename_displacement, filename_normal, 1, 1, frame, 16, false, true, true, true);