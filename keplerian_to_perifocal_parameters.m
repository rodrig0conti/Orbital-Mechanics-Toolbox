function [r,v] = keplerian_to_perifocal_parameters(a,e,i,Omega,omega,theta)


mu=398600;
v_e=-sqrt(mu/p)*sin(theta);
v_p=sqrt(mu/p)*(e+cos(theta));
r_e=a*(1-e^2)/(1+e*cos(theta))*cos(theta);
r_p=a*(1-e^2)/(1+e*cos(theta))*sin(theta);
% Componiamo la matrice di rotazione %
R_omega=[cos(omega) sin(omega) 0; -sin(omega) cos(omega) 0; 0 0 1];
R_i=[1 0 0; 0 cos(i) sin(i); 0 -sin(i) cos(i)];
R_Omega=[cos(Omega) sin(Omega) 0; -sin(Omega) cos(Omega) 0; 0 0 1];

R=R_omega*R_i*R_Omega;
% Troviamo le componenti perifocali
r=R'*[r_e; r_p; 0];
v=R'*[v_e; v_p; 0];
% Controllato tutto %

end