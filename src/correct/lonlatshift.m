function data_shifted = lonlatshift(data, lonShift, latShift)
% Shift a data matrix on a regular lat/lon grid, with all inputs in radians.
% data: M x N matrix (lat x lon), lonRadVec: 1 x N, latRadVec: 1 x M (all in radians)
% lonShiftRad: longitude shift (radians; positive = east)
% latShiftRad: latitude shift (radians; positive = north)
% Returns shiftedData, same size, circular in longitude (periodic), latitude shifted

dLon = 2*pi/size(data, 2);
dLat = pi/size(data, 1);

lonShiftPx = round(lonShift / dLon); % integer grid shift for longitude
latShiftPx = round(latShift / dLat); % integer grid shift for latitude

data_shifted = circshift(data, [latShiftPx, lonShiftPx]);

end
