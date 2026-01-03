function hapke_params = find_hapke_params(filename_maps, lonlat_ref, spectrum_ref, flag_plot)
% FIND_HAPKE_PARAMS  Extract Hapke parameters at a given lon/lat and at a given
% reference spectrum from a list of spectral hapke parameters maps.
%
% Inputs:
%   filename_map : 1xM cell array of strings of full paths or filenames of map‑projected cubes
%                  (each entry read by readImage and having a PDS-style label).
%   lonRef       : scalar double, reference longitude [rad] in the
%                  same convention as IMAGE_MAP_PROJECTION (typically east‑positive).
%   latRef       : scalar double, reference latitude [rad].
%   spectrum_ref: struct with fields
%                   lambda_min: 1xN vector
%                   lambda_max: 1xN vector
%                   values: 1xN vector (responsivity for each bin [lambda_min, lambda_max])
%   flag_plot    : logical scalar, if true generate diagnostic maps and
%                  spectra plots.
%
% Outputs:
%   hapke_params : 1x9 double. [W B C BCO HC BSO HS THETA PHI]

lonRef = lonlat_ref(1);
latRef = lonlat_ref(2);

if ~exist('pdspro_home','file')
    error('Please first install pdspro!')
end

nm = length(filename_maps);
spectrum_list = repmat(struct(), 1, nm);
for ix = 1:nm

    [img, label] = readImage(filename_maps{ix});
    nc = size(img, 1);
    
    % Reference spectrum
    spectrum_list(ix).lambda_min = 1e-9*(label.IMAGE.CENTER_FILTER_WAVELENGTH(1) - 0.5*label.IMAGE.BANDWIDTH(1));
    spectrum_list(ix).lambda_max = 1e-9*(label.IMAGE.CENTER_FILTER_WAVELENGTH(1) + 0.5*label.IMAGE.BANDWIDTH(1));
    spectrum_list(ix).values = 1;
    spectrum_list(ix).sampling = 'piecewise';

    % Interpolate value
    u = label.IMAGE.LINE_SAMPLES;
    v = label.IMAGE.LINES;
    latMax = deg2rad(label.IMAGE_MAP_PROJECTION.MAXIMUM_LATITUDE.value);
    latMin = deg2rad(label.IMAGE_MAP_PROJECTION.MINIMUM_LATITUDE.value);
    lonMax = deg2rad(label.IMAGE_MAP_PROJECTION.EASTERNMOST_LONGITUDE.value);
    lonMin = deg2rad(label.IMAGE_MAP_PROJECTION.WESTERNMOST_LONGITUDE.value);
    mapRes_radPerPx = deg2rad(1/label.IMAGE_MAP_PROJECTION.MAP_RESOLUTION.value);
    [row, col] = lonlat2rc(lonRef, latRef, lonMin, lonMax, latMin, latMax, u, v);
    if row < 1 || row > v || col <0 || col > u
        warning('Trying to read values outside map domain. The value will be set to nan')
        data_filter(:, ix) = nan(1, nc);
    else
        for ic = 1:nc
            data_filter(ic, ix) = double(img(ic, row, col));
        end
    end
    if flag_plot
        sw = ceil(sqrt(nc));
        figure('name',filename_maps{ix});
        c = 0;
        titleAll = label.IMAGE.BAND_NAME;
        lonDomain = lonMin+mapRes_radPerPx/2:mapRes_radPerPx:lonMax-mapRes_radPerPx/2;
        latDomain = latMax-mapRes_radPerPx/2:-mapRes_radPerPx:latMin+mapRes_radPerPx/2;
        for ic = 1:nc
            c = c + 1;
            subplot(sw, sw, c)
            hold on
            imagesc(rad2deg(lonDomain), rad2deg(latDomain), squeeze(img(ic,:,:)));
            scatter(rad2deg(lonRef), rad2deg(latRef), 100, "red", '+')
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

hapke_params = nan(1, nc);
for ic = 1:nc
    hapke_params(ic) = extrapolateSpectralData(spectrum_ref, spectrum_list, data_filter(ic, :), 'nearest', 'pchip', flag_plot);
end

% change to radians the roughness parameter
hapke_params(8) = deg2rad(hapke_params(8));

end