tmt_install();

map_frame = 'body';
flag_vectorized = true;

%% EXAMPLE 

% Arbitrary height map
lat = linspace(pi/5, 2*pi/3, 30) - pi/2;
lon = linspace(pi/5, 3/4*pi, 80);
displacement = cos(lon).*cos(lat + pi/2)';
R = 2 + min(displacement,[],'all');
height = R + displacement;
%height = height + 0.01*randn(size(height)); % add noise

[longrid, latgrid] = meshgrid(lon, lat);

% Conversion to normal map
if flag_vectorized
tic, 
[normal, debug] = height2normal_vec(longrid, latgrid, height, struct('frame',map_frame,'flag_debug',true));
toc,
else
tic,
[normal, debug] = height2normal(longrid, latgrid, height, struct('frame',map_frame,'flag_debug',true));
toc
end

% Conversion to RGB image
rgb = map2rgb(normal, 16);

% PLOT
[lon_mat, lat_mat] = meshgrid(lon, lat);
az_mat = lon_mat;
el_mat = lat_mat;
cart = cart_coord([reshape(height, 1, []); reshape(az_mat, 1, []); reshape(el_mat, 1, [])]);
dirX = reshape(normal(:,:,1),1,[]);
dirY = reshape(normal(:,:,2),1,[]);
dirZ = reshape(normal(:,:,3),1,[]);

figure(), grid on, hold on
surf(rad2deg(lon), rad2deg(lat), height, 'EdgeColor','black')
c = colorbar;
xlabel('longitude [deg]')
ylabel('latitude [deg]')
c.Label.String = 'height [m]';

figure(), grid on, hold on, axis equal
view([1,1,1])
scatter3(cart(1,:), cart(2,:), cart(3, :), 'o');
quiver3(cart(1,:), cart(2,:), cart(3,:), dirX, dirY, dirZ)
xlabel('X')
ylabel('Y')
zlabel('Z')

figure(),
imshow(rgb)

figure(), 
subplot(1,2,2)
surf(rad2deg(lon), rad2deg(lat), reshape(debug.err, size(height)),'EdgeColor','none')
c = colorbar;
xlabel('longitude [deg]')
ylabel('latitude [deg]')
c.Label.String = 'error [-]';
view([0, 90])

subplot(1,2,1)
surf(rad2deg(lon), rad2deg(lat), reshape(debug.algo, size(height)),'EdgeColor','none')
c = colorbar;
xlabel('longitude [deg]')
ylabel('latitude [deg]')
c.Label.String = 'Algorithm';
c.Ticks = [1 2];
c.TickLabels = {'Plane fitting','Mean normal'};
view([0, 90])

%% USING MOON HEIGHT MAP
ldem_map = double(imread('inputs\maps\displacement\moon\ldem_4.tif'));
lon = linspace(-pi, pi, size(ldem_map, 2)); % increasing columns are increasing longitudes
lat = linspace(pi/2, -pi/2, size(ldem_map, 1)); % increasing rows are decreasing latitudes
height = ldem_map*1e3 + 1737.4*1e3;
% % extract portion
% %ix_lon = 300:700;
% %ix_lat = 200:500;
% %ix_lon = 600:800;
% %ix_lat = 300:400;
% %ix_lon = 600:800;
% %ix_lat = 500:720;
% ix_lon = 1:1440;
% ix_lat = 1:720;

% ldem_map = double(imread('inputs\maps\displacement\moon\ldem_16.tif'));
% lon = linspace(-pi, pi, size(ldem_map, 2)); % increasing columns are increasing longitudes
% lat = linspace(pi/2, -pi/2, size(ldem_map, 1)); % increasing rows are decreasing latitudes
% height = ldem_map*1e3 + 1737.4*1e3;
%%extract portion
%ix_lon = 2800:3000;
%ix_lat = 1300:1500;
ix_lon = 600:800;
ix_lat = 300:400;
% ix_lon = 600:800;
% ix_lat = 500:720;
% ix_lon = 1:5760;
% ix_lat = 1:2880;

ldem_map = double(imread('inputs\maps\displacement\moon\SLDEM2015_32_00N_30N_000_045.JP2'));
lon = linspace(0, 45/360*2*pi, size(ldem_map, 2)); % increasing columns are increasing longitudes
lat = linspace(0, 30/360*2*pi, size(ldem_map, 1)); % increasing rows are decreasing latitudes
height = ldem_map + 1737.4*1e3;
%%extract portion
ix_lat = 1:960;
ix_lon = 1:1440;


[longrid, latgrid] = meshgrid(lon(ix_lon), lat(ix_lat));

% Conversion to normal map
if flag_vectorized
tic, 
[normal, debug] = height2normal_vec(longrid, latgrid, height(ix_lat, ix_lon), struct('frame',map_frame,'flag_debug',true));
toc
else
tic, 
[normal, debug] = height2normal(longrid, latgrid, height(ix_lat, ix_lon), struct('frame',map_frame,'flag_debug',true));
toc
end

% Conversion to RGB image
rgb = map2rgb(normal, 16);

% 
fh = figure();
imagesc(rad2deg(lon(ix_lon)), rad2deg(lat(ix_lat)), rgb)
fh.CurrentAxes.YDir = 'normal';
hold on
axis equal
axis on
xlabel('longitude [deg]')
ylabel('latitude [deg]')
title('Normal Map')

% imwrite(rgb,'lnormal_16_iau.png')

%%
%PLOT
[lat_mat, lon_mat] = meshgrid(lat(ix_lat), lon(ix_lon));
az_mat = lon_mat;
el_mat = lat_mat;
cart = cart_coord([reshape(height(ix_lat, ix_lon), 1, []); reshape(az_mat, 1, []); reshape(el_mat, 1, [])]);
dirX = reshape(normal(:,:,1),1,[]);
dirY = reshape(normal(:,:,2),1,[]);
dirZ = reshape(normal(:,:,3),1,[]);

figure(), grid on, hold on
surf(rad2deg(lon(ix_lon)), rad2deg(lat(ix_lat)), height(ix_lat, ix_lon),'EdgeColor','none')
c = colorbar;
xlabel('longitude [deg]')
ylabel('latitude [deg]')
c.Label.String = 'height [m]';

figure(), grid on, hold on, axis equal
view([-172,7])
scatter3(cart(1,:), cart(2,:), cart(3, :), 'o');
h = 1;
quiver3(cart(1,1:h:end), cart(2,1:h:end), cart(3,1:h:end), dirX(1:h:end), dirY(1:h:end), dirZ(1:h:end))
xlabel('X_{IAU}')
ylabel('Y_{IAU}')
zlabel('Z_{IAU}')
cameratoolbar 
view([1,1,1])

figure();
ax1 = subplot(2,1,1);
imagesc(rad2deg(lon(ix_lon)), rad2deg(lat(ix_lat)), ldem_map(ix_lat, ix_lon));
ax1.YDir = 'normal';
hold on
axis equal
xlabel('longitude [deg]')
ylabel('latitude [deg]')
title('Displacement Map')

ax2 = subplot(2,1,2);
imagesc(rad2deg(lon(ix_lon)), rad2deg(lat(ix_lat)), rgb)
ax2.YDir = 'normal';
hold on
axis equal
xlabel('longitude [deg]')
ylabel('latitude [deg]')
title('Normal Map')

figure(), 
subplot(1,2,2), grid on, hold on, axis equal
surf(rad2deg(lon(ix_lon)), rad2deg(lat(ix_lat)), debug.err,'EdgeColor','none')
c = colorbar;
xlabel('longitude [deg]')
ylabel('latitude [deg]')
c.Label.String = 'error [-]';
view([0, 90])

subplot(1,2,1), grid on, hold on, axis equal
surf(rad2deg(lon(ix_lon)), rad2deg(lat(ix_lat)), debug.algo,'EdgeColor','none')
c = colorbar;
xlabel('longitude [deg]')
ylabel('latitude [deg]')
c.Label.String = 'Algorithm';
c.Ticks = [1 2];
c.TickLabels = {'Plane fitting','Mean normal'};
view([0, 90])