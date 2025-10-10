clc;
clear;
%delta_v1,delta_v2,a_t,e_t,i_t,omega_t,Omega_t=trasfDiretto(a_i,e_i,i_i,omega_i,Omega_i,a_f,e_f,i_f,Omega_f)
mu=398600;

% Orbita iniziale %

x_0=-754.0979;
y_0=-8431.0504;
z_0=-4898.8163;

vx_0=4.1080;
vy_0=1.7290;
vz_0=-4.1660;
dth=pi/360;
[a_i,e_i,i_i,Omega_i,omega_i,theta_0]=perifocal_to_keplerian_parameters(x_0,y_0,z_0,vx_0,vy_0,vz_0);


% Orbita finale %

a_f=15620;
e_f=0.25;
i_f=0.5212;
Omega_f=2.2300;
omega_f=1.5800;
theta_f=3.0760;



%Trovo il theta nell'orbita 1 dove c'e la retta di intersezione tra i piani

delta_Omega=Omega_f-Omega_i;
delta_i=i_f-i_i;
alpha=acos(cos(i_i)*cos(i_f)+sin(i_i)*sin(i_f)*cos(delta_Omega));

if delta_Omega>0 && delta_i<0 || delta_Omega<0 && delta_i>0
    u1=acos((cos(i_f)-cos(alpha)*cos(i_i))/(sin(alpha)*sin(i_i)));
    u11=asin((sin(delta_Omega)/sin(alpha))*sin(i_f));

    u2=acos((cos(i_i)-cos(alpha)*cos(i_f))/-(sin(alpha)*sin(i_f)));
    u22=asin((sin(delta_Omega)/sin(alpha))*sin(i_i));

    theta=-u1+2*pi-omega_i;
    omega_2=-u2+2*pi-theta;
end

if delta_Omega>0 && delta_i>0 || delta_Omega<0 && delta_i<0
    u1=acos((cos(i_f)-cos(alpha)*cos(i_i))/-(sin(alpha)*sin(i_i)));
    u11=asin((sin(delta_Omega)/sin(alpha))*sin(i_f));

    u2=acos((cos(i_i)-cos(alpha)*cos(i_f))/(sin(alpha)*sin(i_f)));
    u22=asin((sin(delta_Omega)/sin(alpha))*sin(i_i));

    theta=u1-omega_i;
    omega_2=u2-theta;
end

if pi/2<theta<3*pi/2
    theta_1=theta;
else
    theta_1=theta+pi;
end

%theta é lanomalia di intersezione di cambio piano, quindi il raggio di
%pericentro della bitangente sará
p_i=a_i*(1-e_i.^2);
rpt=p_i/(1+(e_i*cos(theta_1)));    %raggio di pericentro di bitangente

theta_2=0;
p_f=a_f*(1-e_f.^2);
rat=p_f/(1+(e_f*cos(theta_2)));    %raggio di apocentro di bitangente
theta_3t=pi;        %angolo finale in trasferimento
theta_3=0;          %angolo di arrivo in orbita finale
%calcolo parametri di orbita bitangente

e_t=(rat-rpt)/(rat+rpt);
a_t=(rat+rpt)/2;

i_t=i_i;
Omega_t=Omega_i;
omega_t=omega_i+theta_1;

%calcolo delta v della prima manovra

v_t1=sqrt(mu/p_i)*(1+(e_i*cos(theta_1)));   %vel trasversale in orbita1 in theta 1
v_r1=sqrt(mu/p_i)*e_i*sin(theta_1);         %radiale
v_theta_1=[v_t1,v_r1];                      %velocitá in theta 1 dell'orbita iniziale sqrt((v_r1.^2)+(v_t1.^2))

p_t=a_t*(1-e_t.^2);
v_pt=[sqrt(mu/p_t)*(1+e_t);0];              %velocitá del pericentro di ellisse di trasferimento

delta_v1=norm(v_pt-v_theta_1);

v_at=sqrt(mu/p_t)*(1-e_t);

%vel trasversale in orbita2 in theta 2

v_t2=sqrt(mu/p_f)*(1+(e_i*cos(theta_2)));

%angolo tra piani

gamma=alpha;

delta_v2=sqrt((v_t2.^2)+(v_at.^2)-2*v_at*v_t2*cos(gamma));

%tempo attesa da punto iniziale al punto di manovra in orbita iniziale

[delta_t_01] = TOF(a_i,e_i,theta_0,theta_1,mu);     

%tempo orbita di trasferimento

t_t=pi.*sqrt((a_t.^3)/mu);

%tempo di attesa in orbita finale

[delta_t_23] = TOF(a_f,e_f,theta_3,theta_f,mu);

t_totale=(delta_t_01+t_t+delta_t_23)/3600;

delta_v_totale=delta_v1+delta_v2;


% Plot %
th_0=0;
th_f=2*pi;
Terra_3D();
plotOrbit(a_i,e_i,i_i,Omega_i,omega_i,th_0,th_f,dth,mu);
hold on;
grid on;
thf_0=0;
thf_f=2*pi;
plotOrbit(a_f,e_f,i_f,Omega_f,omega_f,thf_0,thf_f,dth,mu);


plotOrbit_trasf(a_t,e_t,i_t,Omega_t,omega_t,theta_2,theta_3t,dth,mu);
legend('Earth','Initial point','Initial orbit','Final orbit entrance maneuver','Final orbit','Transfer orbit entrance maneuver','Direct transfer orbit');
%Equazione di Tsiolkovsky

%percentuale del peso per carburante

p_carburante=1-exp(-(delta_v_totale*1000)/(300*9.81));

