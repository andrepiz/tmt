function hfig = plot_sinusoidal_texture(img, lonlim, latlim)
% plot_sinusoidal_texture   Show texture map (as image matrix) in sinusoidal projection
%   hfig = plot_sinusoidal_texture(img, lonlim, latlim)
%   img:   [nlat x nlon x 3] or [nlat x nlon] image matrix (equirectangular)
%   lonlim: [minLon maxLon] in degrees (e.g., [-180 180])
%   latlim: [minLat maxLat] in degrees (e.g., [-90 90])

    [nlat, nlon, ~] = size(img);
    lon = linspace(deg2rad(lonlim(1)), deg2rad(lonlim(2)), nlon);
    lat = linspace(deg2rad(latlim(1)), deg2rad(latlim(2)), nlat);
    [LON, LAT] = meshgrid(lon, lat);
    X = LON .* cos(LAT);
    Y = LAT;

    hfig = figure('Name', 'Sinusoidal Projection Texture Map');
    surf(X, Y, zeros(size(X)), img, ...
        'EdgeColor', 'none', 'FaceColor', 'texturemap');
    axis equal tight off;
    view(2);
    title('Texture Map in Sinusoidal Projection', 'Interpreter', 'none');
    set(gca, 'YTick', [], 'XTick', []);
end
