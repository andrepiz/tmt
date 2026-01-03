tmt_install()

frame = 'body';
shape = 'cube';
ppd = 4;


lon_lims = [-pi/20, pi/20];
lat_lims = [-pi/6, pi/6];

%% Cube Analytical DEM
fun_front2displ = @(lon, lat, lon_lim, lat_lim, R) -R.*(1 - abs(cos(lat_lim).*cos(lon_lim)./(cos(lat).*cos(lon)))).*(lon >= -abs(lon_lim) & lon <= abs(lon_lim) & lat <= abs(lat_lim.*cos(lon)./cos(lon_lim)) & lat >= -abs(lat_lim.*cos(lon)./cos(lon_lim)));
fun_rear2displ = @(lon, lat, lon_lim, lat_lim, R) -R.*(1 - abs(cos(lat_lim).*cos(lon_lim)./(cos(lat).*cos(lon)))).*((lon <= -abs(lon_lim) | lon >= abs(lon_lim)) & lat <= abs(lat_lim.*cos(lon)./cos(lon_lim)) & lat >= -abs(lat_lim.*cos(lon)./cos(lon_lim)));
fun_left2displ = @(lon, lat, lon_lim, lat_lim, R) -R.*(1 - abs(cos(lat_lim).*sin(lon_lim)./(cos(lat).*sin(lon)))).*(lon >= -pi + abs(lon_lim) & lon <= -abs(lon_lim) & lat <= abs(lat_lim.*sin(lon)./sin(lon_lim)) & lat >= -abs(lat_lim.*sin(lon)./sin(lon_lim)));
fun_right2displ = @(lon, lat, lon_lim, lat_lim, R) -R.*(1 - abs(cos(lat_lim).*sin(lon_lim)./(cos(lat).*sin(lon)))).*(lon >= abs(lon_lim) & lon <= pi - abs(lon_lim) & lat <= abs(lat_lim.*sin(lon)./sin(lon_lim)) & lat >= -abs(lat_lim.*sin(lon)./sin(lon_lim)));

fun_latmin2displ = @(lat, lat_min, R) -R*(1 - cos(pi/2-abs(lat_min))./cos(pi/2-abs(lat))).*(lat <= lat_min & lat <= 0);
fun_latmax2displ = @(lat, lat_max, R) -R*(1 - cos(pi/2-lat_max)./cos(pi/2-lat)).*(lat >= lat_max & lat >= 0);


%% create dem

ngrid = ppd*180;
hlonlat = pi/ngrid;
lon_vec = -pi + hlonlat/2:hlonlat:pi-hlonlat/2;
lat_vec = -pi/2 + hlonlat/2:hlonlat:pi/2 - hlonlat/2;
[lonGrid, latGrid] = meshgrid(lon_vec, lat_vec);

dem = zeros(ngrid, 2*ngrid);
for ilon = 1:2*ngrid
    for ilat = 1:ngrid
        displ_bottomup = fun_latmin2displ(latGrid(ilat, ilon), lat_lims(1), 1) + ...
                         fun_latmax2displ(latGrid(ilat, ilon), lat_lims(2), 1);
        displ_frontrear = fun_front2displ(lonGrid(ilat, ilon), latGrid(ilat, ilon), lon_lims(1), lat_lims(1), 1) + ...
                          fun_rear2displ(lonGrid(ilat, ilon), latGrid(ilat, ilon), lon_lims(2), lat_lims(1), 1);
        displ_leftright = fun_left2displ(lonGrid(ilat, ilon), latGrid(ilat, ilon), lon_lims(1), lat_lims(1), 1) +...
                          fun_right2displ(lonGrid(ilat, ilon), latGrid(ilat, ilon), lon_lims(2), lat_lims(1), 1); 
        dem(ngrid - ilat + 1, ilon) = min([displ_bottomup, displ_frontrear, displ_leftright]);
    end
end

figure()
axes = gca();
imagesc(axes, rad2deg(lon_vec), rad2deg(lat_vec), dem)
axis equal
axes.YDir = 'normal';

%%

filename_displacement = [shape,'_displacement_',num2str(ppd),'.tif'];
filename_normal = [shape,'_normal_', frame,'_',num2str(ppd),'.tif'];

map2tif(filename_displacement, single(dem), 32);
dem2normal(filename_displacement, filename_normal, 1, 1, frame, 16, false, true, true, true);