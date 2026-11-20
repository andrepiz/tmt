pdspro_install()
tmt_install()

%% Raw image file
filenameBand1 = fullfile(tmt_home, 'inputs\maps\albedo\moon\lroc_hyperspectral\WAC_HAPKE_689NM_E350N2250.IMG');
[imgBand1, labelRefBand1] = readImage(filenameBand1);
imgBand1_mod = double(clean_image(imgBand1));

%% Tiff file
% Assess the color channel scaling in the tiff vs raw

filenameBand2 = fullfile(tmt_home, 'inputs\maps\albedo\moon\lroc_hyperspectral\WAC_HAPKE_689NM_E350N2250.tiff');
imgBand2 = imread(filenameBand2);
labelBand2 = imfinfo(filenameBand2);

% domain2 = [0.0184 0.0839];
domain2 = [0.0181 0.0840];

imgBand2_mod = double(clean_image(imgBand2));
imgBand2_mod = matop(imgBand2_mod, 'domain',domain2);

% This means that the raw data has been cut off outside the domain
% and mapped to [0-255].
imgBand1_to_imgBand2 = matop(max(min(imgBand1_mod, domain2(2)), domain2(1)), 'domain', [0 255]);
figure()
grid on, hold on
histogram(imgBand1_to_imgBand2(:), 255,'DisplayName','IMG','Normalization','count')
histogram(imgBand2(:), 255,'DisplayName','TIFF, domained','Normalization','count')

rms(reshape(imabsdiff(double(imgBand2), double(imgBand1_to_imgBand2)), 1, []))

%% RGB file
% Assess the color channel scaling in the tiff single-band vs tiff RGB

filenameRGB = fullfile(tmt_home, 'inputs\maps\albedo\moon\lroc_rgb\WAC_HAPKE_3BAND_E350N2250.tiff');
imgRGB = imread(filenameRGB);
labelRGB = imfinfo(filenameRGB);

%%
nc = 1;
imgBand3 = rgb2color(imgRGB, nc, 1);
imgBand3_mod = double(clean_image(imgBand3));

domain3 = [0.0266 0.0761];

imgBand3_mod = matop(imgBand3_mod, 'domain', domain3);

%rms(reshape(imabsdiff(double(imgBand3_mod), double(imgBand1_mod)), 1, []))

% This means that the raw data has been cut off outside the domain
% and mapped to [0-255].
imgBand1_to_imgBand3 = matop(max(min(imgBand1_mod, domain3(2)), domain3(1)), 'domain', [0 255]);
figure()
grid on, hold on
histogram(imgBand1_to_imgBand3(:), 255,'DisplayName','IMG','Normalization','count')
histogram(imgBand3(:), 255,'DisplayName','TIFF, domained','Normalization','count')

rms(reshape(imabsdiff(double(imgBand3), double(imgBand1_to_imgBand3)), 1, []))

%% PLOT

figure()
subplot(1,3,1)
imagesc(imgBand1_mod)
hold on, axis image
title(filenameBand1)
colorbar
clim(domain2)
subplot(1,3,2)
imagesc(imgBand2_mod)
hold on, axis image
title(imgBand2_mod)
colorbar
clim(domain2)
subplot(1,3,3)
imagesc(imgBand3_mod)
hold on, axis image
title(filenameRGB)
colorbar
clim(domain2)

%% Tiff single-band vs IMG
figure()
imagesc(imabsdiff(imgBand1_mod, imgBand2_mod))
colorbar
clim([0 0.01])

%% Tiff rgb vs Tiff single-band
figure()
imagesc(imabsdiff(imgBand2_mod, imgBand3_mod))
colorbar
clim([0 0.01])

%% Save IMG cleaned as tiff
% tiffCorrect(filenameBand2, [filenameBand1(1:end-4), '_cleaned_pizzetti2026.tiff'], imgBand1_mod, 32, 1);

%%
function R_phys = rgb2color(I, c, gamma)
    % Read red channel (band 1) as double
    R = 255*(double(I(:,:,c))./255).^gamma;       % DN values 0..255

    % From GDAL_METADATA (same for all 3 bands in your header)
    offset = -1.00790513833990003;
    scale  =  1.00790513833990003;
    
    % Convert to physical Hapke reflectance/albedo units
    R_phys = uint8(offset + scale * R);
end

function I = clean_image(I)

% Set to zero missing values
I(I < 0) = 0;

if all(I(1, :) == 0)
    I(1,:) = I(2,:);
end

% Substitute zeros with min value
I(I == 0) = min(I(I>0));

end