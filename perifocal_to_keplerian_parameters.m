function[a,e,i,Omega,omega,theta]=perifocal_to_keplerian_parameters(x,y,z,v_x,v_y,v_z)
r=[x;y;z];
v=[v_x;v_y;v_z];

% velocitá radiale nel punto, serve per valutare
vr=dot(r,v)./norm(r);

% Calcolo i
h=cross(r,v);
i=acos(h(3,1)./norm(h));
% Controllato %

% Calcolo e
e_v=cross(v,h)./398600 -r./norm(r);
e=norm(e_v);
% Controllato %

% Calcolo a
E=(norm(v))^2 /2 -398600/norm(r);
a=-398600/(2*E);
% Controllato %

% Calcolo Omega
K=[0; 0; 1];
N=cross(K,h)./norm(cross(K,h));

if N(2)>=0
    Omega=acos(N(1)/norm(N));
else
    Omega=2*pi-acos(N(1)/norm(N));
end
% Controllato %

% Calcolo omega

if e_v(3)>=0
    omega=acos(dot(N,e_v)/(norm(N).*norm(e)));
    %omega=e_v'*N./(norm(e)*norm(N));
else
    omega=2.*pi-acos(dot(N,e)/norm(N).*norm(e));
    %omega=e_v'*N./(norm(e)*norm(N));

end

% Controllato %

% Calcolo theta
if vr>=0
    theta=acos(dot(e_v,r)./(norm(e_v)*norm(r)));
else
    theta=2.*pi-acos(dot(e_v,r)./(norm(e_v)*norm(r)));

% Controllato %

end