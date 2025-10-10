clear
clc
format long
mu=398600;
dth=pi/360; % Passo di discretizzazione per il plotting

% -----------------------------
% Definizioni Orbita Iniziale
% -----------------------------
x_0=-754.0979;
y_0=-8431.0504;
z_0=-4898.8163;
vx_0=4.1080;
vy_0=1.7290;
vz_0=-4.1660;

% Conversione in elementi Kepleriani
[a_0,e_0,i_0,Omega_0,omega_0,theta_0]=perifocal_to_keplerian_parameters(x_0,y_0,z_0,vx_0,vy_0,vz_0);
th_0=theta_0;
th_f=theta_0+2*pi;

% -----------------------------
% Definizioni Orbita Finale
% -----------------------------
a_f=15620;
e_f=0.25;
i_f=0.5212;
Omega_f=2.2300;
omega_f=1.5800;
theta_f=3.0760; % Anomalia Vera del punto target finale

%% SELEZIONE E PLOT INIZIALE
Terra_3D();
hold on;
grid on;

% Plotta orbita iniziale
plotOrbit_iniziale(a_0,e_0,i_0,Omega_0,omega_0,th_0,th_f,dth,mu);

% Plotta orbita finale
thf_0=theta_f;
thf_f=theta_f+2*pi;
plotOrbit_iniziale(a_f,e_f,i_f,Omega_f,omega_f,thf_0,thf_f,dth,mu);

%% TRASFERIMENTO BI-ELLITTICO COMPLETO DI CAMBIO FORMA + PIANO
% Vengono calcolate 3 manovre (dV1, dV2, dV3) del bi-ellittico
% r_max = 40000 km
[delta_v1,delta_v2, delta_v3,delta_v_tot, a_t, a_t2 , e_t, e_t2, delta_t_biell, theta_1, theta_2, omega_3, alpha]=CambioPiano_Biellittico_completo(a_0,e_0,i_0,Omega_0,omega_0,a_f, e_f, i_f, Omega_f, 40000);

% omega_3 è l'Argomento di Pericentro dell'orbita ausiliaria dopo il cambio di piano (dV3)

% 1. Disegno segmento di trasferimento bi-ellittico (prima elisse)
plotOrbit_iniziale(a_t,e_t,i_0,Omega_0,omega_0,0,theta_2,dth,mu);

% 2. Disegno il tempo di attesa sulla seconda elisse (che ha già il piano finale)
% (theta_2 è il punto dove si esegue dV3 e il cambio piano)
% (Il codice originale suggeriva un tempo di attesa fino a pi, che è il punto di ritorno/apoapside)
% Nota: plotOrbit non disegna niente se th_0 == th_f
plotOrbit(a_t2,e_t2,i_f,Omega_f,omega_3,pi,theta_2,dth,mu); 

% 3. Dopo il cambio piano (dV3), si è sull'orbita ausiliaria 2 (a_t2) con piano finale (i_f, Omega_f)
% Plot del pericentro dell'orbita ausiliaria (prima del dV4)
plotOrbit_pericentro(a_t2,e_t2,i_f,Omega_f,omega_3,pi,2*pi,dth,mu);%tempo di attesa prima di cambio a,e

%% MANOVRA AGGIUNTIVA: CAMBIO ARGOMENTO DI PERICENTRO (omega)
% Eseguita per allineare omega_3 all'omega_f desiderato, sull'orbita finale.
% La manovra avviene sull'orbita finale (a_f, e_f)
[delta_v4,theta_3_options,theta_4_options,type]=changePericenterArg_f(a_f,e_f,omega_3,omega_f);

% Selezione del punto di manovra (theta_3) che minimizza il tempo di attesa
% rispetto al punto theta_2 (fine del biellittico)
temp=(theta_3_options-theta_2);
for i=[1,2]
    if temp(i)<0    
        temp(i)=2*pi+temp(i);
    end
end
if(temp(1)<temp(2))
    [delta_t_23] = TOF(a_f,e_f,theta_2,theta_3_options(1),mu); % tempo attesa per il cambio pericentro
    theta_4=theta_4_options(1); % Fine manovra
    theta_3=theta_3_options(1); % Inizio manovra
else
    [delta_t_23] = TOF(a_f,e_f,theta_2,theta_3_options(2),mu);
    theta_4=theta_4_options(2);
    theta_3=theta_3_options(2);
end 
delta_v_totale = delta_v_tot + delta_v4;

% Plot dell'attesa sull'orbita finale fino al punto di cambio omega (theta_3)
plotOrbit(a_f,e_f,i_f,Omega_f,omega_3,0,theta_3,dth,mu); 

% Plot della manovra di cambio omega
plotOrbit_ultimaman(a_f,e_f,i_f,Omega_f,omega_f,theta_3,theta_4,dth,mu);

% Tempo di volo finale fino al punto target sull'orbita (theta_f)
[delta_t_f] = TOF(a_f,e_f,theta_4,theta_f,mu);

% Tempo di volo da inizio (theta_0) a primo impulso (0)
[delta_t_12]=TOF(a_0,e_0,theta_0,0,mu);

time_of_flight_totale = delta_t_12 + delta_t_biell + delta_t_23 + delta_t_f;

fprintf('---------------------------------------------------------------\n');
fprintf('RISULTATI TRASFERIMENTO BI-ELLITTICO + CAMBIO ARGO. PERICENTRO\n');
fprintf('---------------------------------------------------------------\n');
fprintf('r_max biellittica: 40000 km\n');
fprintf('DV Totale (Biellittico + Cambio Omega): %.4f km/s\n', delta_v_totale);
fprintf('Tempo di Volo Totale: %.2f ore (%.2f giorni)\n', time_of_flight_totale/3600, time_of_flight_totale/(3600*24));
fprintf('\n--- Contributi Delta-V ---\n');
fprintf('DV 1, 2, 3 (Biellittico completo): %.4f km/s\n', delta_v_tot);
fprintf('DV 4 (Pericenter Arg. Change): %.4f km/s\n', delta_v4);
fprintf('---------------------------------------------------------------\n');

legend('Earth','Initial orbit','Initial point','Final orbit','Final point',...
       'Transfer ellipse 1 (dV1)','Wait at r_max (dV2)','Plane Change Man. (dV3)',...
       'Wait to Change Arg. Pericenter (dV4)','Arg. Pericenter Change Man. (dV4)',...
       'Pericenter of Aux Orbit', 'Arg. Pericenter Change Man. End');

view(120, 30);
