clear
clc
format long
mu=398600;

% -----------------------------
% Definizioni Orbita Iniziale
% -----------------------------
x_0=-754.0979;
y_0=-8431.0504;
z_0=-4898.8163;
vx_0=4.1080;
vy_0=1.7290;
vz_0=-4.1660;
dth=pi/360;

% Conversione in elementi Kepleriani
[a_i,e_i,i_i,Omega_i,omega_i,theta_0]=perifocal_to_keplerian_parameters(x_0,y_0,z_0,vx_0,vy_0,vz_0);

% -----------------------------
% Definizioni Orbita Finale
% -----------------------------
a_f=15620;
e_f=0.25;
i_f=0.5212;
Omega_f=2.2300;
omega_f=1.5800;
theta_f=3.0760;

%% CALCOLO PUNTO DI INTERSEZIONE E CAMBIO PIANO
% Calcolo dei parametri geometrici per il cambio piano
delta_Omega=Omega_f-Omega_i;
delta_i=i_f-i_i;
alpha=acos(cos(i_i)*cos(i_f)+sin(i_i)*sin(i_f)*cos(delta_Omega)); % Angolo tra i piani

% Logica per determinare l'anomalia vera (theta) del nodo di intersezione
% e l'argomento di pericentro sull'orbita finale (omega_2)
if (delta_Omega>0 && delta_i<0) || (delta_Omega<0 && delta_i>0)
    u1=acos((cos(i_f)-cos(alpha)*cos(i_i))/(sin(alpha)*sin(i_i)));
    % u11=asin((sin(delta_Omega)/sin(alpha))*sin(i_f)); % Non usato
    u2=acos((cos(i_i)-cos(alpha)*cos(i_f))/-(sin(alpha)*sin(i_f)));
    % u22=asin((sin(delta_Omega)/sin(alpha))*sin(i_i)); % Non usato
    theta=-u1+2*pi-omega_i;
    omega_2=-u2+2*pi-theta;
end
if (delta_Omega>0 && delta_i>0) || (delta_Omega<0 && delta_i<0)
    u1=acos((cos(i_f)-cos(alpha)*cos(i_i))/-(sin(alpha)*sin(i_i)));
    % u11=asin((sin(delta_Omega)/sin(alpha))*sin(i_f)); % Non usato
    u2=acos((cos(i_i)-cos(alpha)*cos(i_f))/(sin(alpha)*sin(i_f)));
    % u22=asin((sin(delta_Omega)/sin(alpha))*sin(i_i)); % Non usato
    theta=u1-omega_i;
    omega_2=u2-theta;
end

% Scelta dell'anomalia vera (theta_1) che definisce il punto di manovra
if theta > pi/2 && theta < 3*pi/2
    theta_1=theta;
else
    theta_1=theta+pi;
end

%% CALCOLO ORBITA DI TRASFERIMENTO (BITANGENTE)
% rpt: raggio di pericentro dell'orbita di trasferimento (al punto theta_1 sull'orbita iniziale)
p_i=a_i*(1-e_i.^2);
rpt=p_i/(1+(e_i*cos(theta_1)));

% rat: raggio di apocentro dell'orbita di trasferimento (al pericentro dell'orbita finale)
theta_2=0; % Anomalia vera del punto di arrivo (pericentro dell'orbita finale)
p_f=a_f*(1-e_f.^2);
rat=p_f/(1+(e_f*cos(theta_2)));

% Parametri dell'orbita di trasferimento
theta_3t=pi;        % Angolo finale del plotting di trasferimento (apocentro)
theta_3=theta_2;    % Angolo di arrivo in orbita finale
e_t=(rat-rpt)/(rat+rpt);
a_t=(rat+rpt)/2;
i_t=i_i; % Il piano non viene cambiato nella prima manovra (dV1)
Omega_t=Omega_i;
omega_t=omega_i+theta_1; % Argomento di pericentro dell'orbita di trasferimento

%% CALCOLO DELTA V (Trasferimento + Cambio Piano)

% Manovra 1: Orbita Iniziale -> Trasferimento (Punto rpt)
v_t1=sqrt(mu/p_i)*(1+(e_i*cos(theta_1)));   % Vel. trasversale in orbita iniziale (1)
v_r1=sqrt(mu/p_i)*e_i*sin(theta_1);         % Vel. radiale in orbita iniziale (1)
v_theta_1=[v_t1,v_r1];                      % Vettore Velocità 2D
v1_norm=sqrt((v_r1.^2)+(v_t1.^2));

p_t=a_t*(1-e_t.^2);
v_pt_t=sqrt(mu/p_t)*(1+e_t);                % Vel. tangenziale del pericentro di ellisse di trasferimento
v_pt_r=0;                                   % Vel. radiale del pericentro di ellisse di trasferimento
v_pt=[v_pt_t,v_pt_r];                       % Vettore Velocità 2D
delta_v1=norm(v_pt-v_theta_1);

% Manovra 2: Trasferimento -> Orbita Finale (Punto rat) CON Cambio Piano
v_at=sqrt(mu/p_t)*(1-e_t);                  % Vel. tangenziale all'apocentro del trasferimento
v_t2=sqrt(mu/p_f)*(1+(e_f*cos(theta_2)));   % Vel. trasversale in orbita finale (2)
gamma=alpha;                                % Angolo di rollio = Angolo tra i piani
delta_v2=sqrt((v_t2.^2)+(v_at.^2)-2*v_at*v_t2*cos(gamma));

%% CALCOLO TEMPO DI VOLO
% Tempo attesa da punto iniziale al punto di manovra in orbita iniziale
[delta_t_01] = TOF(a_i,e_i,theta_0,theta_1,mu);     
% Tempo orbita di trasferimento (semi-ellisse)
t_t=pi.*sqrt((a_t.^3)/mu);
% Tempo di attesa in orbita finale (fino al punto target)
[delta_t_23] = TOF(a_f,e_f,theta_3,theta_f,mu);

% Tempo e Delta V Totale
t_totale=(delta_t_01+t_t+delta_t_23);
delta_v_totale=delta_v1+delta_v2;

%% RISULTATI E OUTPUT
fprintf('---------------------------------------------------\n');
fprintf('RISULTATI TRASFERIMENTO DIRETTO (BITANGENTE + CAMBIO PIANO)\n');
fprintf('---------------------------------------------------\n');
fprintf('DV Totale: %.4f km/s\n', delta_v_totale);
fprintf('Tempo di Volo Totale: %.2f ore (%.2f giorni)\n', t_totale/3600, t_totale/(3600*24));
fprintf('\n--- Contributi Delta-V ---\n');
fprintf('DV 1 (Initial Burn): %.4f km/s\n', delta_v1);
fprintf('DV 2 (Final Burn + Plane Change): %.4f km/s\n', delta_v2);

% Calcolo del consumo di carburante (Tsiolkovsky)
% Assumendo Isp = 300s
Isp = 300;
g0 = 9.81 / 1000; % [km/s^2]
p_carburante=1-exp(-(delta_v_totale)/(Isp*g0));
fprintf('---------------------------------------------------\n');
fprintf('Percentuale di massa di carburante richiesta (Isp=300s): %.2f%%\n', p_carburante * 100);
fprintf('---------------------------------------------------\n');


%% PLOTTING
th_plot_start=0;
th_plot_end=2*pi;

Terra_3D();
hold on;
grid on;

% Orbita Iniziale
plotOrbit(a_i,e_i,i_i,Omega_i,omega_i,th_plot_start,th_plot_end,dth,mu);

% Orbita Finale
plotOrbit(a_f,e_f,i_f,Omega_f,omega_f,th_plot_start,th_plot_end,dth,mu);

% Segmento di attesa su orbita iniziale
plotOrbit_trasf(a_i,e_i,i_i,Omega_i,omega_i,theta_0,theta_1,dth,mu);

% Orbita di Trasferimento (dV1)
plotOrbit_ultimaman(a_t,e_t,i_t,Omega_t,omega_t,0,theta_3t,dth,mu);

% Segmento di attesa su orbita finale
plotOrbit_trasf(a_f,e_f,i_f,Omega_f,omega_f,theta_3,theta_f,dth,mu);


legend('Earth','Initial orbit','Final orbit','Wait to Transfer','Transfer orbit entrance maneuver','Transfer orbit end maneuver','Wait to Target');

view(120, 30);
