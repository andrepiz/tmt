%% LROC CGI - 2019
% The red channel contains the 643 nm band, while green and blue were created from 
% different linear combinations of the 566 and 415 nm bands to more nearly center
% them on 532 nm (green) and 472 nm (blue). A gamma of 2.8 was applied 
% (the LROC data is linear), and the channels were multiplied by (0.935, 1.005, 1.04) 
% to balance the color. The intensity range (0.16, 0.4) was mapped into the full 
% (0, 255) 8-bit range per channel
%
% R, G and B: 643E-9, 532E-9, 472E-9

maps(1).filename = 'lroc_color_poles_2k.tif';
maps(1).depth = 8.0;
maps(1).encoding = 'linear';
maps(1).scale = (0.4-0.16)./[0.935, 1.005, 1.04];
maps(1).shift = 0.16./[0.935, 1.005, 1.04];
maps(1).gamma = 2.8;
maps(1).dimension = 'hyperspectral';
maps(1).lambda_mid = [643E-9, 532E-9, 472E-9];

%% LROC CGI - 2025
% Two versions of the color map are now available. The newer version (above) 
% was produced in December of 2025 using commercial image processing software. 
% It preserves more of the color and dynamic range of the source data and 
% adds greater detail in the polar regions. Both color maps were assembled 
% from three of the seven wavelength bands of the LROC color data, with 
% the 643 nm band representing the red channel, 566 nm the green, 
% and 415 nm the blue. Exposure and white balance were adjusted to more 
% closely match human vision, and small data dropouts at high latitudes were inpainted.
%
% R, G and B: 643E-9, 566E-9, 415E-9
% SRGB!!
maps(2).filename = 'lroc_color_16bit_srgb_4k.tif';
maps(2).depth = 16.0;
maps(2).encoding = 'srgb';
maps(2).scale = (0.4-0.16)./[0.935, 1.005, 1.04];
maps(2).shift = 0.16./[0.935, 1.005, 1.04];
maps(2).gamma = 2.8;
maps(2).dimension = 'hyperspectral';
maps(2).lambda_mid = [643E-9, 566E-9, 415E-9];