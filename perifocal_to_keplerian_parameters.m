function [a,e,i,Omega,omega,theta] = perifocal_to_keplerian_parameters(x,y,z,v_x,v_y,v_z)
mu = 398600;
r = [x;y;z];
v = [v_x;v_y;v_z];

% velocita' radiale, serve per il segno di theta
vr = dot(r,v)./norm(r);

% i
h = cross(r,v);
i = acos(h(3,1)./norm(h));

% e
e_v = cross(v,h)./mu - r./norm(r);
e = norm(e_v);

% a
E = (norm(v))^2/2 - mu/norm(r);
a = -mu/(2*E);

% Omega
K = [0; 0; 1];
N = cross(K,h)./norm(cross(K,h));
if N(2) >= 0
    Omega = acos(N(1)/norm(N));
else
    Omega = 2*pi - acos(N(1)/norm(N));
end

% omega
if e_v(3) >= 0
    omega = acos(dot(N,e_v)/(norm(N)*norm(e_v)));
else
    omega = 2*pi - acos(dot(N,e_v)/(norm(N)*norm(e_v)));
end

% theta
if vr >= 0
    theta = acos(dot(e_v,r)/(norm(e_v)*norm(r)));
else
    theta = 2*pi - acos(dot(e_v,r)/(norm(e_v)*norm(r)));
end
end