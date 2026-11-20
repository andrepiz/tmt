function [hapke_params, hapke_params_spectrum] = ...
    find_hapke_params_point(filename_maps, lonlat_point, spectrum_ref, flag_plot)
% FIND_HAPKE_PARAMS_POINT  Extract Hapke parameters at a given lon/lat point and across a given
% reference spectrum from a list of spectral hapke parameters maps.
%
% Inputs:
%   filename_map : 1xM cell array of strings of full paths or filenames of map‑projected cubes
%                  (each entry read by readImage and having a PDS-style label).
%   lonlat_point  : 1x2 double, longitude and latitude [rad] of the evaluation point in the
%                  same convention of the provided maps (typically east‑positive).
%   spectrum_ref: struct with fields
%                   lambda_min: 1xN vector
%                   lambda_max: 1xN vector
%                   values: 1xN vector (responsivity for each bin [lambda_min, lambda_max])
%   flag_plot    : logical scalar, if true generate diagnostic maps and
%                  spectra plots.
%
% Outputs:
%   hapke_params : 1x9 double. Hapke parameters integrated in the spectrum [W B C BCO HC BSO HS THETA PHI]
%   hapke_params_spectrum : Nx9 double. Hapke parameters for each waveband [W B C BCO HC BSO HS THETA PHI]

if isempty(which('pdspro_home'))
    error('Please first install PDS Pro from https://github.com/andrepiz/pdspro.')
end

lonEval = lonlat_point(1);
latEval = lonlat_point(2);

nm = length(filename_maps);
spectrum_list = repmat(struct(), 1, nm);
for im = 1:nm

    [img, label] = readImage(filename_maps{im});
    nc = size(img, 1);
    
    % Reference spectrum
    spectrum_list(im).lambda_min = 1e-9*(label.IMAGE.CENTER_FILTER_WAVELENGTH(1) - 0.5*label.IMAGE.BANDWIDTH(1));
    spectrum_list(im).lambda_max = 1e-9*(label.IMAGE.CENTER_FILTER_WAVELENGTH(1) + 0.5*label.IMAGE.BANDWIDTH(1));
    spectrum_list(im).values = 1;
    spectrum_list(im).sampling = 'piecewise';

    % Interpolate value
    u = label.IMAGE.LINE_SAMPLES;
    v = label.IMAGE.LINES;
    latMax = deg2rad(label.IMAGE_MAP_PROJECTION.MAXIMUM_LATITUDE.value);
    latMin = deg2rad(label.IMAGE_MAP_PROJECTION.MINIMUM_LATITUDE.value);
    lonMax = deg2rad(label.IMAGE_MAP_PROJECTION.EASTERNMOST_LONGITUDE.value);
    lonMin = deg2rad(label.IMAGE_MAP_PROJECTION.WESTERNMOST_LONGITUDE.value);
    mapRes_radPerPx = deg2rad(1/label.IMAGE_MAP_PROJECTION.MAP_RESOLUTION.value);
    [rowEval, colEval] = lonlat2rc(lonEval, latEval, lonMin, lonMax, latMin, latMax, u, v);
    if rowEval < 1 || rowEval > v || colEval <0 || colEval > u
        warning('Trying to read values outside map domain. The value will be set to nan')
        data_filter(1:nc, im) = nan;
    else
        for ic = 1:nc
            data_filter(ic, im) = double(img(ic, rowEval, colEval));
        end
    end
    if flag_plot
        sw = ceil(sqrt(nc));
        figure('name',filename_maps{im});
        c = 0;
        titleAll = label.IMAGE.BAND_NAME;
        lonDomain = lonMin+mapRes_radPerPx/2:mapRes_radPerPx:lonMax-mapRes_radPerPx/2;
        latDomain = latMax-mapRes_radPerPx/2:-mapRes_radPerPx:latMin+mapRes_radPerPx/2;
        for ic = 1:nc
            c = c + 1;
            subplot(sw, sw, c)
            hold on
            imagesc(rad2deg(lonDomain), rad2deg(latDomain), squeeze(img(ic,:,:)));
            scatter(rad2deg(lonEval), rad2deg(latEval), 100, "red", '+')
            set(gca(), 'YDir','normal')
            colorbar
            xlabel('lon [deg]')
            ylabel('lat [deg]')
            xlim(rad2deg([lonMin, lonMax]))
            ylim(rad2deg([latMin, latMax]))
            title(titleAll{ic})
        end
    end
end

ns = length(spectrum_ref.lambda_min);
hapke_params = nan(1, nc);
hapke_params_spectrum = nan(ns, nc);
for ic = 1:nc
    [hapke_params(ic), hapke_params_spectrum(:, ic)] = integrateMultispectrum(spectrum_list, data_filter(ic, :), spectrum_ref, 'linear', 'linear', false, flag_plot);
end

% change to radians the roughness parameter
hapke_params(8) = deg2rad(hapke_params(8));
hapke_params_spectrum(:,8) = deg2rad(hapke_params_spectrum(:,8));

end