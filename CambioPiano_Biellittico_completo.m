function [delta_v1,delta_v2, delta_v3,delta_v_tot, a_t, a_t2 , e_t, e_t2, delta_t, theta, theta_2, omega_biell, alpha]=CambioPiano_Biellittico_completo(a_i,e_i,i_i,Omega_i,omega_i,a_f, e_f, i_f, Omega_f, rmax)
%esegue un cambio di piano (cambio di i inclinazione e Omega ascensione
%retta) con strategia biellittica, + anche il cambio di forma dell'orbita
% Theta è l'angolo a cui si esegue la manovra, 
% omega_biell è l'anomalia di pericentro dell'orbita di uscita dal
% trasferimento biellittico.
format long
%rmax è la distanza a cui si arriva con biellittico

%la prima parte è uguale al cambiopiano normale, per calcolare
%l'intersezione tra i due piani (non metto la funz cambiopiano perchè
%cambia la condizione theta, io voglio quella più vicina non più lontana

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
    omega_temp=-u2+2*pi-theta;
end

if delta_Omega>0 & delta_i>0 | delta_Omega<0 & delta_i<0
    u1=acos((cos(i_f)-cos(alpha)*cos(i_i))/-(sin(alpha)*sin(i_i)));
    u11=asin((sin(delta_Omega)/sin(alpha))*sin(i_f));

    u2=acos((cos(i_i)-cos(alpha)*cos(i_f))/(sin(alpha)*sin(i_f)));
    u22=asin((sin(delta_Omega)/sin(alpha))*sin(i_i));

    theta=u1-omega_i;
    omega_temp=u2-theta;
end

if pi/2<theta<3*pi/2 %voglio fare la manovra nel punto più vicino perchè poi da li mi allontano molto per fare il cambio piano, almeno con le nostre orbite
    theta=theta-pi; 
    
else
    theta=theta; 
end

% considero il punto di manovra come il pericentro dell'ellisse del biellittico
p_i=a_i*(1-e_i^2);
rpt=p_i/(1+e_i*cos(theta)); % raggio pericentro prima ellittica
rat=rmax;
a_t=(rpt+rat)/2; %semiasse maggiore biellitica
e_t=(rat-rpt)/(rat+rpt);     %eccentricitá di biellitica
p_bt=a_t*(1-e_t^2);        %Semilato retto biellitica

%{ 
chiamo: 
    v1 vel punto inizio biellittica
    vt1p vel della prima ellisse nel pericentro (punto di manovra 1 coincide
        con il pericentro dell'ellisse di trasferimeto).
    vt1a
    vt2a=vt1a+delta_v2
    

%}

v1=[sqrt(mu/p_i)*(1+e_i*cos(theta)); sqrt(mu/p_i)*(e_i*sin(theta)) ]; %[trasfersale; radiale]
vt1p=[sqrt(mu/p_bt)*(1+e_t); 0 ];

delta_v1=norm(vt1p-v1);
delta_t1=pi*sqrt(a_t^3/mu); %dal pto di manovra 1 al secondo (ad rmax)

vt1a=sqrt(mu/p_bt)*(1-e_t);


rpf=a_f*(1-e_f)   %raggio di pericentro orbita finale
%orbita di trasferimento 2 (dopo 2 manovre):
a_t2=(rpf+rmax)/2;
e_t2=(rmax-rpf)/(rpf+rmax);
p_t2=a_t2*(1-e_t2^2);

vt2a=sqrt(mu/p_t2)*(1-e_t2);
delta_v2=abs(vt2a-vt1a);

omega_t1=omega_i+theta;
[delta_v3,omega_3,theta_2]=changeOrbitalPlane(a_t2,e_t2,i_i,Omega_i,omega_t1,i_f,Omega_f);
[delta_t2] = TOF(a_t2,e_t2,pi,theta_2,mu);%attesa fino a cambiopiano

% ora facciamo il cambio di forma, quindi aspettiamo di arrivare al
% pericentro (il raggio di pericentro è già giusto) e rallentiamo
vt2p=sqrt(mu/p_t2)*(1+e_t2);
pf=a_f*(1-e_f^2);
vfp=sqrt(mu/pf)*(1+e_f);  %velocità nel perielio dell'orbita grande come quella finale
delta_v4=abs(vt2p-vfp);
[delta_t3] = TOF(a_t2,e_t2,theta_2,0,mu);



delta_v_tot=delta_v1+delta_v2+delta_v3+delta_v4;
delta_t=delta_t1+delta_t2+delta_t3;
omega_biell=omega_3;
%eq di carnot

