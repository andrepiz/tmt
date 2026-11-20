tmt_install()
pdspro_install()    % required to read PDS files. Download and install from https://github.com/andrepiz/pdspro/tree/develop

%%
% The script test the function find_hapke_ssa_domain which can be used to
% find the domain of the Moon SSA at any given wavelength using the Hapke
% parameters map.

% Choose a region of the provided maps and a spectrum for evaluation
lonRange = [0 2*pi];
latRange = [-pi/2 pi/2]; % Same region of lroc_color_16bit_srgb_4k
lambda_mid = [643E-9, 566E-9, 415E-9]; % Same wavelengths of lroc_color_16bit_srgb_4k 
lambda_mid = [643E-9, 532E-9, 472E-9]; % Same wavelengths of lroc_color_poles_2k

lonRange = [0, 1.571025975472545];
latRange = [0, 1.221960125073679]; % Same region of WAC_HAPKE_3BAND_E350N0450
lambda_mid = [689E-9, 415E-9, 321E-9]; % Same wavelengths of WAC_HAPKE_3BAND_E350N0450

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

% Return Hapke SSA domain at a given wavelength
%  [SSA_min SSA_max] 
albedo_domain = find_hapke_ssa_domain(filepath_maps, lonRange, latRange, lambda_mid, flag_plot);