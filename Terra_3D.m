function Terra_3D(Rt)
% terra_3d - disegna la Terra come sfera con texture nel plot
%
% Terra_3D(Rt)
%   Rt = raggio medio terrestre [km] (opzionale, default 6371.01)
%
% la texture originale (Marco Nugnes, 2020) veniva scaricata da internet,
% ma il link e' morto. adesso legge earth.jpg dalla cartella del progetto.

if nargin < 1
    Rt = 6371.01;   % [km]
end

% leggo la texture dal disco invece che da un url
% (earth.jpg deve stare nella stessa cartella di questo file)
Earth_image = 'earth.jpg';

background_plot = 'w';
figure('Color', background_plot);
hold on;
grid on;
axis equal;
xlabel('X [km]');
ylabel('Y [km]');
zlabel('Z [km]');
view(120,30);

% sfera
npanels = 180;
[x, y, z] = ellipsoid(0, 0, 0, Rt, Rt, Rt, npanels);
globe = surf(x, y, -z, 'FaceColor', 'none', 'EdgeColor', 'none');

% applico la texture
cdata = imread(Earth_image);
alpha = 1;
set(globe, 'FaceColor', 'texturemap', 'CData', cdata, ...
           'FaceAlpha', alpha, 'EdgeColor', 'none');
end
