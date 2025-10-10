%% trasferimento NON-standard: biellittico completo di cambio forma - cambio w
clc
clear
format long
mu=398600;
x_0=-754.0979;
y_0=-8431.0504;
z_0=-4898.8163;
vx_0=4.1080;
vy_0=1.7290;
vz_0=-4.1660;

i_f=0.5212;
Omega_f=2.2300;
omega_f=1.5800;
theta_f=3.0760;
a_f=15620;
e_f=0.25;
dth=pi/360;
[a_0,e_0,i_0,Omega_0,omega_0,theta_0]=perifocal_to_keplerian_parameters(x_0,y_0,z_0,vx_0,vy_0,vz_0);

th_0=theta_0;
th_f=theta_0+2*pi;
Terra_3D();
plotOrbit_iniziale(a_0,e_0,i_0,Omega_0,omega_0,th_0,th_f,dth,mu);
hold on;
grid on;
thf_0=theta_f;
thf_f=theta_f+2*pi;
plotOrbit_iniziale(a_f,e_f,i_f,Omega_f,omega_f,thf_0,thf_f,dth,mu);

[delta_v1,delta_v2, delta_v3,delta_v_tot, a_t, a_t2 , e_t, e_t2, delta_t, theta, theta_2, omega_3, alpha]=CambioPiano_Biellittico_completo(a_0,e_0,i_0,Omega_0,omega_0,a_f, e_f, i_f, Omega_f, 40000);

omega_2=omega_0+theta;
plotOrbit_iniziale(a_t,e_t,i_0,Omega_0,omega_2,0,theta_2,dth,mu);%disegno biellittica
plotOrbit(a_t2,e_t2,i_0,Omega_0,omega_2,pi,theta_2,dth,mu)%non disegna niente perchè theta_2=pi, è il tempo di attesa fino al cambio piano
%18358
% a questo punto viene eseguito il cambio piano
plotOrbit_pericentro(a_t2,e_t2,i_f,Omega_f,omega_3,pi,2*pi,dth,mu);%tempo di attesa prima di cambio a,e

[delta_v4,theta_3,theta_4,type]=changePericenterArg_f(a_f,e_f,omega_3,omega_f);



temp=(theta_4-theta_3); %serve per far funzionare il controllo su qual è il primo punto di manovra che incontro per il cambio pericentro

for i=[1,2]
    if temp(i)<0    
        temp(i)=2*pi-temp(i);
    end
end

if(temp(1)<temp(2))
    [delta_t_23] = TOF(a_f,e_f,theta_2,theta_3(1),mu); %% tempo attesa cambio pericentro
    theta_4=theta_4(1);
    theta_3=theta_3(1);
else
    [delta_t_23] = TOF(a_f,e_f,theta_2,theta_3(2),mu);
    theta_4=theta_4(2);
    theta_3=theta_3(2);
end 


plotOrbit(a_f,e_f,i_f,Omega_f,omega_3,0,theta_3,dth,mu); %lo tolgo perchè
%è sovrapposto all'orbita finale
legend('Earth','Initial orbit','Initial point','Final orbit','Final point','Transfer ellipse 1','Transfer orbit entrance maneuver','Transfer orbit change maneuver','Waiting time before final \omega change','Transfer ellipse 2','Final orbit entrance point');
[delta_t_f] = TOF(a_f,e_f,theta_4,theta_f,mu);
[delta_t_12]=TOF(a_0,e_0,theta_0,0,mu);