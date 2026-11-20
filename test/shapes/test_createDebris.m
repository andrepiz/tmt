%% Create textures

flag_plot = true;

[Rbody_cube] = createShapeTextures('cube', [0.2 0.2 0.2], 4, 'body', flag_plot); % [a, b, c] = [front, side, height]
[Rbody_plate] = createShapeTextures('plate', [0.4 0.5 0.1], 4, 'body', flag_plot);
[Rbody_stick] = createShapeTextures('stick', [0.5 0.2 0.2], 4, 'body', flag_plot);

[Rbody_hockey] = createShapeTextures('hockey', [0.8 0.4 0.4], 4, 'body', flag_plot); % [a, b, c] = [Radius, Height of Floor, Height of Ceiling]
[Rbody_capsule] = createShapeTextures('capsule', [0.8 0.4 0.4], 4, 'body', flag_plot);  % [a, b, c] = [Radius, Height of Floor, Height of Ceiling]

[Rbody_cylinder] = createShapeTextures('cylinder', [0.3 0.2], 4, 'body', flag_plot); % [a, b] = [Height, Diameter]



