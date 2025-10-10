function plotOrbit_pericentro(a,e,i,Omega,omega,th_0,th_f,dth,mu)
% Function to plot the orbit and the earth in a 3D figure

% Parameters:
% a - Major semiaxis [km]
% e - Eccentricity []
% i - Orbit inclination [rad]
% Omega - RAAN [rad]
% omega - pericenter anomaly [rad]
% th_0 - Initial true anomaly [rad]
% th_f - Final true anomaly [rad]
% dth - True anomaly discretization step [rad]
% mu - Gravitational constant [km^3 /s^2]

th_v=th_0:dth:th_f;

if (e==1)
    %p=2*Rp;
    r=(p./(1+cos(th_v)));
    
else
    r=(a*(1-e.^2))./(1+e.*cos(th_v));
end

R_omega=[cos(omega) sin(omega) 0; -sin(omega) cos(omega) 0; 0 0 1];
R_i=[1 0 0; 0 cos(i) sin(i); 0 -sin(i) cos(i)];
R_Omega=[cos(Omega) sin(Omega) 0; -sin(Omega) cos(Omega) 0; 0 0 1];

R_tot=(R_omega*R_i*R_Omega)';

x=[;];
y=[;];
z=[;];

for i=1:length(th_v)
    v=R_tot*[r(i)*cos(th_v(i)); r(i)*sin(th_v(i)); 0];
    x=[x, v(1)];
    y=[y, v(2)];
    z=[z, v(3)];

end
plot3(x,y,z,'LineWidth',1.3);
hold on

r_p= a*(1-e^2)/(1+e*cos(0));
r_p_eci=R_tot*[r_p; 0; 0];
plot3(r_p_eci(1),r_p_eci(2),r_p_eci(3),'.', 'markersize', 15);
legend('pericentro orbita')
end