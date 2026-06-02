function albedo_domain = find_hapke_ssa_domain(filename_maps, lonRange, latRange, lambda_mid, flag_plot)
% FIND_HAPKE_SSA_DOMAIN  Extract the Hapke Single-Scattering Albedo (SSA) domain
% (minimum and maximum value) on a provided lon/lat region and at a given wavelength
% from a list of spectral hapke parameters maps.
%
% Inputs:
%   filename_map : 1xM cell array of strings of full paths or filenames of map‑projected cubes
%                  (each entry read by readImage and having a PDS-style label).
%   lonRange:      1x2 double [rad]
%   latRange:      1x2 double [rad]
%   lambda_mid:    1xN vector
%   flag_plot    : logical scalar, if true generate diagnostic maps and
%                  spectra plots.
%
% Outputs:
%   albedo_domain  : 2x1 SSA_min, SSA_max in the requested region

if isempty(lonRange)
    lonRange = [-pi pi];
end
if isempty(latRange)
    latRange = [-pi/2 pi/2];
end

spectrum_ref.lambda_min = lambda_mid; 
spectrum_ref.lambda_max = lambda_mid; 
spectrum_ref.values = ones(size(lambda_mid)); 

[~, ~, ~, ~, hapke_params_min_spectrum, hapke_params_max_spectrum] = ...
    find_hapke_params_region(filename_maps, [lonRange; latRange], spectrum_ref, flag_plot);

albedo_domain = [hapke_params_min_spectrum(:, 1), hapke_params_max_spectrum(:, 1)];
albedo_domain = max(albedo_domain, 0);
albedo_domain = min(albedo_domain, 1);

end