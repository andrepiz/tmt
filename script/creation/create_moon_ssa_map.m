abram_install();

%% Choose map

% %--- Global 2019
% filename_map = fullfile(abram_home, 'inputs\maps\albedo\moon\lroc_cgi\lroc_color_poles_8k.tif');
% wl = [643E-9, 532E-9, 472E-9];
% bitDepth = 8;
% encoding = 'linear';
% scale = (0.4-0.16)./[0.935, 1.005, 1.04];
% shift = 0.16./[0.935, 1.005, 1.04];
% gamma = [2.8, 2.8, 2.8];
% filename_map_new = [filename_map(1:end-4), '_SSA_8bit_643NM532NM472NM_pizzetti2026.tif'];

%--- Global 2025
filename_map = fullfile(abram_home, 'inputs\maps\albedo\moon\lroc_cgi\lroc_color_16bit_srgb_8k.tif');
wl = [643E-9, 566E-9, 415E-9];
bitDepth = 16;
encoding = 'srgb';
scale = [0.21    0.20    0.15];   % see find_albedo_map_domain
shift = [0.21    0.21    0.20];   % see find_albedo_map_domain
gamma = [2.8, 2.8, 2.8];
filename_map_new = [filename_map(1:end-4), '_SSA_16bit_srgb_643NM566NM415NM_pizzetti2026.tif'];

%%

img_quantized = imread(filename_map);
img_encoded = digital2analog(img_quantized, 1, bitDepth, 1);
img_linear = decodeImage(img_encoded, encoding);

clear ssa

figure()
for ix = 1:3

    % Conversion to physical values (PRNF)
    img_linear(:,:,ix) = matop(img_linear(:,:,ix), 'scale', scale(ix));
    img_linear(:,:,ix) = matop(img_linear(:,:,ix), 'shift', shift(ix));
    img_linear(:,:,ix) = matop(img_linear(:,:,ix), 'gamma', gamma(ix));

    % Conversion to physical values (SSA)
    ssa(:,:,ix) = pnrf2ssa(img_linear(:,:,ix), 'moon','linear', wl(ix));

    subplot(3,1,ix)
    imagesc(ssa(:,:,ix))
    colorbar
    colormap('turbo')
end

%% Quantize and decode
ssa_encoded = encodeImage(ssa, encoding);
ssa_quantized = digital2digital(ssa_encoded, 1, bitDepth);

figure()
imshow(ssa_quantized)

%% Save
tiffCorrect(filename_map, filename_map_new, ssa_quantized, bitDepth, 1)