tmt_install()
pdspro_install()    % required to read PDS files. Download and install from https://github.com/andrepiz/pdspro/tree/develop

%%

% Where to evaluate Hapke parameters?
lonRange = [deg2rad(190), deg2rad(212)];
latRange = [deg2rad(22.6), deg2rad(28.6)];
lonLatRegion = [lonRange; latRange];
lonLatRegion = [];

% Use your camera spectrum
spectrum_ref.lambda_min = [450e-9, 600e-9, 750e-9];
spectrum_ref.lambda_max = [600e-9, 750e-9, 820e-9];
spectrum_ref.values = [1 1 1];
spectrum_ref.sampling = "piecewise";

% Hapke parameters maps retrievable from https://data.lroc.im-ldi.com/lroc/view_rdr/WAC_HAPKEPARAMMAP
mapspath = "C:\Users\andpi\OneDrive - Politecnico di Milano\03_PhD\06_Work\tmt\inputs\maps\hapke\moon\";
filepath_maps = mapspath + ["WAC_HAPKEPARAMMAP_321NM.IMG",...
                    "WAC_HAPKEPARAMMAP_360NM.IMG",...
                    "WAC_HAPKEPARAMMAP_415NM.IMG",...
                    "WAC_HAPKEPARAMMAP_566NM.IMG",...
                    "WAC_HAPKEPARAMMAP_604NM.IMG",...
                    "WAC_HAPKEPARAMMAP_643NM.IMG",...
                    "WAC_HAPKEPARAMMAP_689NM.IMG"];

% Visualize Hapke parameters retrieval and interpolation
flag_plot = false;

% Return Hapke params in the location provided integrated across the spectrum
%  [albedo, b_HG, c_HG, B0_CBOE, h_CBOE, B0_SHOE, h_SHOE, roughness, filling_factor] 
[hapke_params_median, hapke_params_min, hapke_params_max, ...
    hapke_params_median_spectrum, hapke_params_min_spectrum, hapke_params_max_spectrum] = ...
    find_hapke_params_region(filepath_maps, lonLatRegion, spectrum_ref, flag_plot);