pdspro_install()
tmt_install()

%% RAW LROC Hapke-Normalized tile
% 643 NM
% 35.0N, 225.0E
filenameImgRaw = fullfile(tmt_home, 'inputs\maps\albedo\moon\lroc_hyperspectral\WAC_HAPKE_643NM_E350N2250.IMG');
[imgRaw, labelImgRaw] = readImage(filenameImgRaw);
imgRaw = clean_image(imgRaw);

%% LROC CGI - 2019
% The red channel contains the 643 nm band, while green and blue were created from 
% different linear combinations of the 566 and 415 nm bands to more nearly center
% them on 532 nm (green) and 472 nm (blue). A gamma of 2.8 was applied 
% (the LROC data is linear), and the channels were multiplied by (0.935, 1.005, 1.04) 
% to balance the color. The intensity range (0.16, 0.4) was mapped into the full 
% (0, 255) 8-bit range per channel
%
% R, G and B: 643E-9, 532E-9, 472E-9
% Crop: lon [-180, 90], lat [0 70]

filenameRGB2019 = 'inputs\maps\albedo\moon\lroc_cgi\lroc_color_poles_8k.tif';
nc = 1;
imgGlobalRGB2019_uint8 = imread(fullfile(abram_home, filenameRGB2019));
imgGlobalRGB2019 = digital2analog(imgGlobalRGB2019_uint8(:,:,nc), 1, 8, 1);
szImgGlobalRGB2019 = size(imgGlobalRGB2019);
winCropImgGlobalRGB2019 = round([szImgGlobalRGB2019(2)*(1 - 360/360), szImgGlobalRGB2019(1)*(1/2-70/180), szImgGlobalRGB2019(2)*(90/360), szImgGlobalRGB2019(1)*70/180]);
xVisImgGlobalRGB2019 = round([0, 90/360]*szImgGlobalRGB2019(2));
yVisImgGlobalRGB2019 = round([1/2-70/180, 1/2]*szImgGlobalRGB2019(1));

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

filenameRGB2025 = 'inputs\maps\albedo\moon\lroc_cgi\lroc_color_16bit_srgb_8k.tif';
imgGlobalRGB2025_uint16 = imread(fullfile(abram_home, filenameRGB2025));
nc = 1;
imgGlobalRGB2025_srgb = digital2analog(imgGlobalRGB2025_uint16(:,:,nc), 1, 16, 1);
imgGlobalRGB2025 = decodeImage(imgGlobalRGB2025_srgb, 'srgb');
szImgGlobalRGB2025 = size(imgGlobalRGB2025);
winCropImgGlobalRGB2025 = round([szImgGlobalRGB2025(2)*(1 - 360/360), szImgGlobalRGB2025(1)*(1/2-70/180), szImgGlobalRGB2025(2)*(90/360), szImgGlobalRGB2025(1)*70/180]);
xVisImgGlobalRGB2025 = round([0, 90/360]*szImgGlobalRGB2025(2));
yVisImgGlobalRGB2025 = round([1/2-70/180, 1/2]*szImgGlobalRGB2025(1));

%% 2019 vs 2025
figure()
subplot(1,2,1)
imagesc(imgGlobalRGB2019)
hold on, axis image
title(filenameRGB2019)
colorbar
clim([0 1])
subplot(1,2,2)
imagesc(imgGlobalRGB2025)
hold on, axis image
title(filenameRGB2025)
colorbar
clim([0 1])


%% Forward transformation: Physical to DN
% The red channel contains the 643 nm band, while green and blue were created from 
% different linear combinations of the 566 and 415 nm bands to more nearly center
% them on 532 nm (green) and 472 nm (blue). A gamma of 2.8 was applied 
% (the LROC data is linear), and the channels were multiplied by (0.935, 1.005, 1.04) 
% to balance the color. The intensity range (0.16, 0.4) was mapped into the full 
% (0, 255) 8-bit range per channel

imgRaw_2019transform = double(imgRaw);
imgRaw_2019transform_gammaed = 0.935*(imgRaw_2019transform.^(1/2.8));
imgRaw_2019transform_domained = (imgRaw_2019transform_gammaed - 0.16)/(0.4 - 0.16);

imgRaw_2025transform = double(imgRaw);
imgRaw_2025transform_gammaed = 0.935*(imgRaw_2025transform.^(1/2.8));
imgRaw_2025transform_domained = (imgRaw_2025transform_gammaed - 0.16)/(0.4 - 0.16);

cl = [0 255];

figure()
subplot(2,2,1)
imagesc(imgRaw_2019transform_domained*255)
colorbar
clim(cl)
hold on, axis image
colormap('gray')
title('Raw data transformed to 2019 map')

subplot(2,2,2)
imagesc(imgGlobalRGB2019*255)
colorbar
clim(cl)
hold on, axis image
xlim(xVisImgGlobalRGB2019)
ylim(yVisImgGlobalRGB2019)
colormap('gray')
title('2019 map')

subplot(2,2,3)
imagesc(imgRaw_2025transform_domained*255)
colorbar
clim(cl)
hold on, axis image
colormap('gray')
title('Raw data transformed to 2025 map')

subplot(2,2,4)
imagesc(imgGlobalRGB2025*255)
colorbar
clim(cl)
hold on, axis image
xlim(xVisImgGlobalRGB2019)
ylim(yVisImgGlobalRGB2019)
colormap('gray')
title('2025 map')

%% Backward transformation: DN to Physical

cl = [0.0184 0.0839];

imgGlobal2019_rawTransform = double(imgGlobalRGB2019);
imgGlobal2019_rawTransform_undomained = imgGlobal2019_rawTransform*(0.4-0.16) + 0.16;
imgGlobal2019_rawTransform_ungammaed = (imgGlobal2019_rawTransform_undomained/0.935).^2.8;

imgGlobal2015_rawTransform = double(imgGlobalRGB2025);
imgGlobal2015_rawTransform_undomained = imgGlobal2015_rawTransform*(0.4-0.16) + 0.16;
imgGlobal2015_rawTransform_ungammaed = (imgGlobal2015_rawTransform_undomained/0.935).^2.8; %+0.006; % TO STAY THE SAME TO 2019
%imgBand3_domained = matop(imgBand3_ungammaed, 'domain', [0.010624865986900, 0.092788780145311]);


figure()
subplot(1,3,1)
imagesc(imgRaw)
colorbar
clim(cl)
hold on, axis image
colormap('turbo')
title('Raw data')

subplot(1,3,2)
imagesc(imgGlobal2019_rawTransform_ungammaed)
colorbar
clim(cl)
hold on, axis image
xlim(xVisImgGlobalRGB2019)
ylim(yVisImgGlobalRGB2019)
colormap('turbo')
title('2019 map transformed to raw data')

subplot(1,3,3)
imagesc(imgGlobal2015_rawTransform_ungammaed)
colorbar
clim(cl)
hold on, axis image
xlim(xVisImgGlobalRGB2025)
ylim(yVisImgGlobalRGB2025)
colormap('turbo')
title('2025 map transformed to raw data')

%%
function I = clean_image(I)

% Set to zero missing values
I(I < 0) = 0;

if all(I(1, :) == 0)
    I(1,:) = I(2,:);
end

% Substitute zeros with min value
I(I == 0) = min(I(I>0));

end