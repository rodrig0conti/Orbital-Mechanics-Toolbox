function [delta_v,theta_2,theta_3,type]=changePericenterArg_f(a,e,omega_2,omega_f)
mu=398600;
p=a.*(1-e.^2);

%funzione per fare due orbite coplanari non coassiali into planari coassiali
%METTERE GLI ANGOLI IN RADIANTI

%theta_2 sono i due angoli di intercezione nell'orbita uno per il cambio orbita
%theta_3 sono i due angoli di intercezione nell'orbita uno per il cambio orbita

%primo step e determinare se i pericentri hanno direzione "concorde"

omegat1=omega_f+(pi/2); %angoli temporali per determinare l'orientamiento tra le 2 omega

omegat2=omega_f-(pi/2);

if omegat1>2*pi
    omegat1=omegat1-2*pi;
end

if omegat2<0
    omegat2=omegat2+2*pi;
end

if omega_2<omegat1 || omega_2>omegat2
    type=1
else
    type=0
end

if type==1
    delta_omega=omega_f-omega_2;
    theta_2(1)=delta_omega/2;
    theta_2(2)=(delta_omega/2)+pi;

    theta_3(1)=(2*pi)-theta_2(1);
    theta_3(2)=(2*pi)-theta_2(2);
    
else
    delta_omega=pi+omega_f-omega_2;
    theta_2(1)=delta_omega/2;
    theta_2(2)=(delta_omega/2)+pi;

    theta_3(1)=(2*pi)-theta_2(1);
    theta_3(2)=(2*pi)-theta_2(2);

end

%calcolo delta_v
delta_v=abs(2*sqrt(mu/p)*e*sin(delta_omega/2));

    % type=variabile che indica se i vettori eccentricità sono concordi o
% discordi in verso, verrà utilizzata in seguito per distinguere i vari casi 
% nella funzione bitangentTransfer 

end






