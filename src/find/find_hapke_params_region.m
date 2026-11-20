function [hapke_params_median, hapke_params_min, hapke_params_max, ...
    hapke_params_median_spectrum, hapke_params_min_spectrum, hapke_params_max_spectrum] = ...
    find_hapke_params_region(filename_maps, lonlat_region, spectrum_ref, flag_plot)
% FIND_HAPKE_PARAMS_REGION Extract Hapke parameters median and domain within a given l
% on/lat region and across a given reference spectrum from a list of spectral hapke parameters maps.
%
% Inputs:
%   filename_map : 1xM cell array of strings of full paths or filenames of map‑projected cubes
%                  (each entry read by readImage and having a PDS-style label).
%   lonlat_region  : 2x2 double, first row is starting longitude and ending longitude, second row is 
%                   starting latitude and ending latitude [rad] in the same convention of the provided maps (typically east‑positive).
%   spectrum_ref: struct with fields
%                   lambda_min: 1xN vector
%                   lambda_max: 1xN vector
%                   values: 1xN vector (responsivity for each bin [lambda_min, lambda_max])
%   flag_plot    : logical scalar, if true generate diagnostic maps and
%                  spectra plots.
%
% Outputs:
%   hapke_params_median : 1x9 double. Median Hapke parameters integrated in the spectrum [W B C BCO HC BSO HS THETA PHI]
%   hapke_params_median_spectrum : Nx9 double. Median Hapke parameters for each waveband [W B C BCO HC BSO HS THETA PHI]
%   hapke_params_min : 1x9 double. Min Hapke parameters integrated in the spectrum [W B C BCO HC BSO HS THETA PHI]
%   hapke_params_min_spectrum : Nx9 double. Min Hapke parameters for each waveband [W B C BCO HC BSO HS THETA PHI]
%   hapke_params_max : 1x9 double. Max Hapke parameters integrated in the spectrum [W B C BCO HC BSO HS THETA PHI]
%   hapke_params_max_spectrum : Nx9 double. Max Hapke parameters for each waveband [W B C BCO HC BSO HS THETA PHI]

if isempty(lonlat_region)
    lonlat_region = [-pi pi; -pi/2 pi/2];
end

if isempty(which('pdspro_home'))
    error('Please first install PDS Pro from https://github.com/andrepiz/pdspro.')
end

lonRegionStart = lonlat_region(1,1);
lonRegionEnd = lonlat_region(1,2);
latRegionStart = lonlat_region(2,1);
latRegionEnd = lonlat_region(2,2);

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
    [rowStart, colStart] = lonlat2rc(lonRegionStart, latRegionEnd, lonMin, lonMax, latMin, latMax, u, v);
    [rowEnd, colEnd] = lonlat2rc(lonRegionEnd, latRegionStart, lonMin, lonMax, latMin, latMax, u, v);
    if rowStart < 1 || rowStart > v || colStart < 0 || colStart > u || ...
        rowEnd < 1 || rowEnd > v || colEnd < 0 || colEnd > u
        warning('Values outside map domain will be ignored.')
        rowStart = min(max(rowStart, 1), v);
        rowEnd = min(max(rowEnd, 1), v);
        colStart = min(max(colStart, 1), u);
        colEnd = min(max(colEnd, 1), u);
    end
    for ic = 1:nc
        data_median(ic, im) = median(img(ic, rowStart:rowEnd, colStart:colEnd),'all');
        data_min(ic, im) = min(img(ic, rowStart:rowEnd, colStart:colEnd), [],'all');
        data_max(ic, im) = max(img(ic, rowStart:rowEnd, colStart:colEnd), [],'all');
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
            rectangle('Position', rad2deg([lonRegionStart, latRegionStart, lonRegionEnd-lonRegionStart, latRegionEnd-latRegionStart]), 'EdgeColor', 'red')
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
hapke_params_median = nan(1, nc);
hapke_params_median_spectrum = nan(ns, nc);
hapke_params_min = nan(1, nc);
hapke_params_min_spectrum = nan(ns, nc);
hapke_params_max = nan(1, nc);
hapke_params_max_spectrum = nan(ns, nc);
for ic = 1:nc
    [hapke_params_median(ic), hapke_params_median_spectrum(:, ic)] = integrateMultispectrum(spectrum_list, data_median(ic, :), spectrum_ref, 'linear', 'linear', false, flag_plot);
    [hapke_params_min(ic), hapke_params_min_spectrum(:, ic)] = integrateMultispectrum(spectrum_list, data_min(ic, :), spectrum_ref, 'linear', 'linear', false, flag_plot);
    [hapke_params_max(ic), hapke_params_max_spectrum(:, ic)] = integrateMultispectrum(spectrum_list, data_max(ic, :), spectrum_ref, 'linear', 'linear', false, flag_plot);
end

% change to radians the roughness parameter
hapke_params_median(8) = deg2rad(hapke_params_median(8));
hapke_params_median_spectrum(:, 8) = deg2rad(hapke_params_median_spectrum(:, 8));
hapke_params_min(8) = deg2rad(hapke_params_min(8));
hapke_params_min_spectrum(:, 8) = deg2rad(hapke_params_min_spectrum(:, 8));
hapke_params_max(8) = deg2rad(hapke_params_max(8));
hapke_params_max_spectrum(:, 8) = deg2rad(hapke_params_max_spectrum(:, 8));

end