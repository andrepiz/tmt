function [dem, lonGrid, latGrid, radius_ref] = obj2dem(X, Y, Z, res_px, radius_ref, method_gridding, method_interp, fix_wrap_rows_cols, auto_center)
%OBJ2DEM  Convert 3D Cartesian OBJ vertices to height DEM on lon/lat grid.
%
%   [dem, lonGrid, latGrid] = OBJ2DEM(X, Y, Z, res_px)
%   [...] = OBJ2DEM(X, Y, Z, res_px, radius_ref, method, auto_center, use_scattered)
%
%   Inputs (body-fixed Cartesian, e.g. OBJ .v vertices)
%     X,Y,Z      - 1xN row vectors of scattered points
%     res_px     - [nLat nLon] e.g. [1024 2048]
%     radius_ref - (opt) ref radius (scalar); [] -> mean(R) [web:21]
%     method     - (opt) interp: 'linear' (def), 'nearest', 'natural', 'cubic'
%     auto_center(opt) - true: subtract mean(XYZ) (def false)
%
%   Outputs
%     dem        - nLat x nLon heights (R - radius_ref, NaN-free)
%     lonGrid    - lon pixel centers (-π to π)
%     latGrid    - lat pixel centers (π/2 to -π/2)

arguments
    X (1,:) double
    Y (1,:) double
    Z (1,:) double
    res_px (1,2) double {mustBePositive}
    radius_ref (1,1) double = nan      % Optional scalar
    method_gridding char {mustBeMember(method_gridding, {'griddata','scatteredInterpolant'})} = 'scatteredInterpolant'
    method_interp char {mustBeMember(method_interp, {'linear','nearest','natural','cubic'})} = 'linear'
    fix_wrap_rows_cols (1,2) = [0 0]
    auto_center logical = false
end

% Reshape to Nx3 points
pts = [X(:), Y(:), Z(:)];

% Auto-center at body mean if flagged
if auto_center
    center = mean(pts);
    pts = pts - center;
end

% Convert to spherical [R; lon; lat]
sph = sph_coord_fast(pts');
Rdata = sph(1,:);
londata = sph(2,:);
latdata = sph(3,:);

% Pixel-center equirectangular grid (uniform angular)
radPerPx_lon = 2*pi / res_px(1);
radPerPx_lat = pi / res_px(2);
lonq = 0 + radPerPx_lon/2 : radPerPx_lon : 2*pi - radPerPx_lon/2;
latq =  pi/2 - radPerPx_lat/2 : -radPerPx_lat : -pi/2 + radPerPx_lat/2;
[lonGrid, latGrid] = meshgrid(lonq, latq);  % Shape: nLat x nLon

switch method_gridding
    case 'griddata'
        % griddata + fillmissing: classic but NaNs outside hull, then inpaint
        Rraw = griddata(wrapTo2Pi(londata), latdata, Rdata, lonGrid, latGrid, method_interp);
        if any(isnan(Rraw))
            % First circshift the matrix to fill missing values at the poles.
            Rshift = circshift(circshift(Rraw, res_px(2)/2, 1), res_px(1)/2, 2);
            Rshift = fillmissing(Rshift, 'linear');   % Nearest first
            Rclean = circshift(circshift(Rshift, -res_px(2)/2, 1), -res_px(1)/2, 2);
        end
    case 'scatteredInterpolant'
        F = scatteredInterpolant(wrapTo2Pi(londata)', latdata', Rdata');
        Rclean = F(lonGrid, latGrid);
end

if fix_wrap_rows_cols(1) > 0
    % Fix wrapping ROWS (poles) - SEPARATE north and south pole
    pxSpan = fix_wrap_rows_cols(1);
    % --- NORTH POLE (rows 1 to pxSpan) ---
    % Interpolate from rows (pxSpan+1) and (pxSpan+2)
    x_north = [pxSpan+1; pxSpan+2];
    v_north = Rclean(x_north, :);
    xq_north = 1:pxSpan;
    Rclean(xq_north, :) = interp1(x_north, v_north, xq_north, 'linear','extrap');
    % --- SOUTH POLE (rows N-pxSpan+1 to N) ---
    % Interpolate from rows (N-pxSpan) and (N-pxSpan-1)
    x_south = [res_px(2)-pxSpan; res_px(2)-pxSpan-1];
    v_south = Rclean(x_south, :);
    xq_south = res_px(2)-pxSpan+1:res_px(2);
    Rclean(xq_south, :) = interp1(x_south, v_south, xq_south, 'linear','extrap');
end

if fix_wrap_rows_cols(2) > 0
    % Fix wrapping columns (0 and 360 deg) of the given span
    Rshift = circshift(Rclean, res_px(1)/2, 2);
    % Interpolate bad region
    pxSpan = fix_wrap_rows_cols(2);
    x = [res_px(1)/2 - pxSpan-1; res_px(1)/2 + pxSpan + 1];
    v = Rshift(:, x);
    xq = res_px(1)/2 - pxSpan:res_px(1)/2 + pxSpan;
    Rshift(:, xq) = interp1(x, v', xq, 'linear','extrap')';
    Rclean = circshift(Rshift, -res_px(1)/2, 2);
end

% Auto reference radius from valid grid points
if isnan(radius_ref)
    radius_ref = mean(Rclean(:), 'omitnan');
end

% Topographic height DEM
dem = Rclean - radius_ref;

end