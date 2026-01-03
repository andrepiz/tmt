tmt_install()

imgPath = "inputs\maps\albedo\moon\apollo_metric\";
imgFilenames = {'AMCAM_075E15NA.tif','AMCAM_075E12NA.tif','AMCAM_075E09NA.tif','AMCAM_075E06NA.tif','AMCAM_075E03NA.tif',...
    'AMCAM_078E15NA.tif','AMCAM_078E12NA.tif','AMCAM_078E09NA.tif','AMCAM_078E06NA.tif','AMCAM_078E03NA.tif',...
    'AMCAM_081E15NA.tif','AMCAM_081E12NA.tif','AMCAM_081E09NA.tif','AMCAM_081E06NA.tif','AMCAM_081E03NA.tif'};

img = mosaicMap(imgPath+imgFilenames, [5, 3]);

imgVis = imresize(img, 0.1);

figure(), imshow(imgVis)

tiffCorrect(imgPath+imgFilenames{1}, imgPath+"AMCAM_075084E1500NA.tif", img, 8, 1)
