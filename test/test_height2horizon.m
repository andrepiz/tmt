tmt_install();

flag_vectorized = true;

%% EXAMPLE 

% Arbitrary height map
lat = linspace(pi/5, 2*pi/3, 30) - pi/2;
lon = linspace(pi/5, 3/4*pi, 80);
displacement = cos(lon).*cos(lat + pi/2)';
R = 2 + min(displacement,[],'all');
height = R + displacement;
%height = height + 0.01*randn(size(height)); % add noise
height(2:8, 40:50) = 0.8*height(2:8, 40:50);

[longrid, latgrid] = meshgrid(lon, flip(lat));

% Conversion to critical elevation map
if flag_vectorized
    tic, 
    horizon = height2horizon_vec(longrid, latgrid, height, struct('granularity',1));
    toc,
else
    tic,
    horizon = height2horizon_par(longrid, latgrid, height, struct('granularity',1));
    toc
end

% PLOT
[lon_mat, lat_mat] = meshgrid(lon, lat);
az_mat = lon_mat;
el_mat = lat_mat;
cart = cart_coord([reshape(height, 1, []); reshape(az_mat, 1, []); reshape(el_mat, 1, [])]);

figure(), grid on, hold on
surf(rad2deg(lon), rad2deg(lat), height, 'EdgeColor','black')
c = colorbar;
xlabel('longitude [deg]')
ylabel('latitude [deg]')
c.Label.String = 'height [m]';
xlim(rad2deg([lon(1), lon(end)]))
ylim(rad2deg([lat(1), lat(end)]))

figure(),
grid on, hold on
axis equal
surf(rad2deg(lon), rad2deg(lat), rad2deg(horizon),'EdgeColor','none')
cb = colorbar;
cb.Label.String = 'Critical Elevation [deg]';
xlabel('longitude [deg]')
ylabel('latitude [deg]')
xlim(rad2deg([lon(1), lon(end)]))
ylim(rad2deg([lat(1), lat(end)]))

figure(), grid on, hold on, axis equal
view([1,1,1])
scatter3(cart(1,:), cart(2,:), cart(3, :), [], horizon(:));
xlabel('X')
ylabel('Y')
zlabel('Z')

%% MOON
lon0 = -0.4*pi;
lat0 = -0.3*pi/2;
kgran = 0.4;

% Interpolate displacement map
displ_map = 1e3*double(imread('ldem_4.tif'));
Rbody = 1737.4e3;
height_map = Rbody + displ_map;

lon_lims = [-pi pi];
lat_lims = [-pi/2, pi/2];

lat = linspace(lat_lims(1), lat_lims(end), size(displ_map, 1));
lon = linspace(lon_lims(1), lon_lims(end), size(displ_map, 2));
[longrid, latgrid] = meshgrid(lon, flip(lat));

horizon = height2horizon_vec(longrid, latgrid, height_map, struct('granularity',1));

% PLOT
figure(),
grid on, hold on
axis equal
surf(rad2deg(lon), rad2deg(lat), rad2deg(horizon),'EdgeColor','none')
cb = colorbar;
cb.Label.String = 'Critical Elevation [deg]';
xlabel('longitude [deg]')
ylabel('latitude [deg]')
xlim(rad2deg([lon(1), lon(end)]))
ylim(rad2deg([lat(1), lat(end)]))