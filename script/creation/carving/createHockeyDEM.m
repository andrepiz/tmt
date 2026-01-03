tmt_install()

frame = 'body';
shape = 'hockey';
ppd = 4;
np = 100;

filename_displacement = ['hockey_displacement_',num2str(ppd),'.tif'];
filename_normal = ['hockey_normal_', frame,'_',num2str(ppd),'.tif'];

lon_lims = [-pi, pi];
lat_lims = [-pi/10, pi/10];

%% Hokey Analytical DEM function
fun_latmin2displ = @(lat, lat_min, R) -R*(1 - cos(pi/2-abs(lat_min))./cos(pi/2-abs(lat))).*(lat <= lat_min & lat <= 0);
fun_latmax2displ = @(lat, lat_max, R) -R*(1 - cos(pi/2-lat_max)./cos(pi/2-lat)).*(lat >= lat_max & lat >= 0);

%
lat_vec_example = linspace(-pi/2, pi/2, np);
lon_vec_example = linspace(-pi, pi, np);
lat_cutoff_bottom = fun_latmin2displ(lat_vec_example, lat_lims(1), 1);
lat_cutoff_up = fun_latmax2displ(lat_vec_example, lat_lims(2), 1);
lat_cutoff = lat_cutoff_up + lat_cutoff_bottom;

figure()
subplot(1,3,1),
grid on, hold on
plot(rad2deg(lat_vec_example), lat_cutoff_up, 'bo')
plot(rad2deg(lat_vec_example), lat_cutoff_bottom, 'go')
plot(rad2deg(lat_vec_example), lat_cutoff, 'r')
legend('Up','Bottom','All')
xlabel('Latitude [deg]')
ylabel('Displacement [radii]')

subplot(1,3,3), grid on, hold on
view([0, 90])
[lat_vec_grid, lon_vec_grid] = meshgrid(lat_vec_example, lon_vec_example);
dem = meshgrid(lat_cutoff);
surf(rad2deg(lon_vec_grid), rad2deg(lat_vec_grid), dem, 'EdgeColor','none')
xlabel('Longitude[deg]')
ylabel('Latitude  [deg]')
zlabel('Displacement [radii]')


%% Create dem

ngrid = ppd*180;
hlonlat = pi/ngrid;
lon_vec = -pi + hlonlat/2:hlonlat:pi-hlonlat/2;
lat_vec = -pi/2 + hlonlat/2:hlonlat:pi/2 - hlonlat/2;
[lonGrid, latGrid] = meshgrid(lon_vec, lat_vec);

dem = zeros(ngrid, 2*ngrid);
for ilon = 1:2*ngrid
    for ilat = 1:ngrid
        displ_lat = fun_latmax2displ(latGrid(ilat, ilon), lat_lims(2), 1) + fun_latmin2displ(latGrid(ilat, ilon), lat_lims(1), 1);
        dem(ngrid - ilat + 1, ilon) = displ_lat;
    end
end

figure()
axes = gca();
imagesc(axes, rad2deg(lon_vec), rad2deg(lat_vec), dem)
axis equal
axes.YDir = 'normal';

%% Create Maps

map2tif(filename_displacement, single(dem), 32);

dem2normal(filename_displacement, filename_normal, 1, 1, frame, 16, false, true, true, true);