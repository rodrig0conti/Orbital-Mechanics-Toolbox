function [delta_v,omega_f,theta]=changeOrbitalPlane(a,e,i_i,Omega_i,omega_i,i_f,Omega_f)
%Omega anomalia di pericentro
format long;
mu=398600;
delta_Omega=Omega_f-Omega_i;
delta_i=i_f-i_i;
alpha=acos(cos(i_i)*cos(i_f)+sin(i_i)*sin(i_f)*cos(delta_Omega));

if delta_Omega>0 & delta_i<0 | delta_Omega<0 & delta_i>0
    u1=acos((cos(i_f)-cos(alpha)*cos(i_i))/(sin(alpha)*sin(i_i)));
    u11=asin((sin(delta_Omega)/sin(alpha))*sin(i_f));

    u2=acos((cos(i_i)-cos(alpha)*cos(i_f))/-(sin(alpha)*sin(i_f)));
    u22=asin((sin(delta_Omega)/sin(alpha))*sin(i_i));

    theta=-u1+2*pi-omega_i;
    omega_f=-u2+2*pi-theta;
end
if delta_Omega>0 & delta_i>0 | delta_Omega<0 & delta_i<0
    %aqui pude haber cometido un error
    u1=acos((cos(i_f)-cos(alpha)*cos(i_i))/-(sin(alpha)*sin(i_i)));
    u11=asin((sin(delta_Omega)/sin(alpha))*sin(i_f));

    u2=acos((cos(i_i)-cos(alpha)*cos(i_f))/(sin(alpha)*sin(i_f)));
    u22=asin((sin(delta_Omega)/sin(alpha))*sin(i_i));

    theta=u1-omega_i;
    omega_f=u2-theta;
end

if pi/2<theta<3*pi/2
    theta_2=theta;
else
    theta_2=theta+pi;
end

p=a.*(1-e.^2);
v_theta=sqrt(mu/p)*(1+e.*cos(theta));
delta_v=2*v_theta*sin(alpha/2);