function [delta_v1, delta_v2,delta_t,trasf,a_t,e_t,theta_4,theta_5]=bitangentTransfer(a_i,e_i,a_f,e_f,type) 
mu=398600;
%misure orbita 1
p1=a_i.*(1-e_i.^2);
rp1=p1/(1+e_i);
ra1=p1/(1-e_i);
v_p1=sqrt(mu/p1)*(1+e_i);           %velocitá al pericentro di orbita 1
v_a1=sqrt(mu/p1)*(1-e_i);            %velocitá all'apocentro di orbita 1


%misure orbita 2
p2=a_f.*(1-e_f.^2);
rp2=p2/(1+e_f);
ra2=p2/(1-e_f);
v_a2=sqrt(mu/p2)*(1-e_f);            %velocitá all'apocentro orbita 2
v_p2=sqrt(mu/p2)*(1+e_f);            %velocitá al pericentro di orbita 2

if type==1
    %eccentricitá  allineate, considerare se il pericentro del orbita 1 é
    %maggiore dell'apocentro della orbita finale e viceversa.

     if ra2>rp1
         
         %trasferimento da pericento orbita 1 a apocentro orbita
         %finale.Trasferimento_tipo1
         at1=(rp1+ra2)/2;                        % semiasse maggiore di trasferimento
         et1=(ra2-rp1)/(ra2+rp1);               %eccentricitá orbita di trasferimento
         pt1=at1*(1-et1.^2);
         v_pt1=sqrt(mu/pt1)*(1+et1);             %velocitá al pericentro dell'orbita di trasferimento                    
         v_at1=sqrt(mu/pt1)*(1-et1);              %velocitá al apocentro dell'orbita di trasferimento 

         delta_v1_type1=abs(v_p1-v_pt1); 
         delta_v2_type1=abs(v_at1-v_a2);
     end
            

     if ra2<rp1    %implica che il ra2<rp1. quindi uso ra2 come rpt1 e uso rp1 come rat1. rpt1=ra2, rat1=rp1
         at1=(ra2+rp1)/2;
         et1=(rp1-ra2)/(ra2+rp1);
         pt1=at1*(1-et1.^2);
         v_pt1=sqrt(mu/pt1)*(1+et1);
         v_at1=sqrt(mu/pt1)*(1-et1);

         delta_v1_type1=abs(v_at1-v_p1);

         delta_v2_type1=abs(v_pt1-v_a2);
     
           
     end


     if ra1<rp2
         %trasferimento da apocentro orbita iniziale a pericentro orbita finale.
         %Trasferimento_tipo2
         %Quindi ra1=rpt ed rp2=rat

         at2=(ra1+rp2)/2; 
         et2=(rp2-ra1)/(ra1+rp2);
         pt2=at2*(1-et2.^2);
         v_pt2=sqrt(mu/pt2)*(1+et2); 
         v_at2=sqrt(mu/pt2)*(1-et2);

         delta_v1_type2=abs(v_a1-v_pt2);
            
         delta_v2_type2=abs(v_at2-v_p2);
     end

     if ra1>rp2
         at2=(ra1+rp2)/2;
         et2=(ra1-rp2)/(ra1+rp2);
         pt2=at2*(1-et2.^2);
         v_pt2=sqrt(mu/pt2)*(1+et2);
         v_at2=sqrt(mu/pt2)*(1-et2);

         delta_v1_type2=abs(v_a1-v_at2);

         delta_v2_type2=abs(v_pt2-v_p2);
     end

     if (delta_v2_type2+delta_v1_type2)>( delta_v2_type1+delta_v1_type1)
         trasf=('trasferimento conveniente:da pericento orbita 1 a apocentro orbita finale');
         theta_4=0; %punto inizio manovra
         theta_5=pi; %punto finale di manovra bitangente
         delta_v1=delta_v1_type1;
         delta_v2=delta_v2_type1;
         a_t=at1;
         e_t=et1;
     else
         trasf= ('trasferimento conveniente: da apocentro orbita iniziale a pericentro orbita finale');
         delta_v1=delta_v1_type2;
         delta_v2=delta_v2_type2;
         theta_4=pi;
         theta_5=0;
         e_t=et2;
         a_t=at2;
     end
end


if type==0    %se i vettori eccentricitá hanno verso opposto

    %trasferimento da pericentro 1 ad pericentro 2. trasferimento_type1

    if rp1<rp2
        %Quindi il rpt=rp1 e rp2=rat

        %trasferimento da apocentro 1 ad pericentro di orbita di trasferimento_type1
        at1=(rp1+rp2)/2;
        et1=(rp2-rp1)/(rp1+rp2);
        pt1=at1*(1-et1.^2);
        v_pt1=sqrt(mu/pt1)*(1+et1);
        v_at1=sqrt(mu/pt1)*(1-et1);

        delta_v1_type1=abs(v_p1-v_pt1);

        %trasferimento  da apocentro di trasferimento ad apocentro di orbita finale

        delta_v2_type1=abs(v_at1-v_p2);
    end


    if rp1>rp2
        %Quindi rp1=rat, ed rp2=rpt

        %da pericentro orbita 1 a apocentro di orbita di
        %trasferimento_type2
        at1=(rp1+rp2)/2;
        et1=(rp1-rp2)/(rp1+rp2);
        pt1=at1*(1-et1.^2);
        v_pt1=sqrt(mu/pt1)*(1+et1);
        v_at1=sqrt(mu/pt1)*(1-et1);

        delta_v1_type1=abs(v_p1-v_at1);
        
        delta_v2_type1=abs(v_pt1-v_p2);

    end

    if ra1<ra2  %Quindi ra1=rpt, ra2=rat
        at2=(ra1+ra2)/2;
        et2=(ra2-ra1)/(ra2+ra1);
        pt2=at2*(1-et2.^2);
        v_pt2=sqrt(mu/pt2)*(1+et2);
        v_at2=sqrt(mu/pt2)*(1-et2);

        delta_v1_type2=abs(v_a1-v_pt2);
        
        delta_v2_type2=abs(v_at2-v_a2);
    end
    if ra1>ra2
        at2=(ra1+ra2)/2;
        et2=(ra1-ra2)/(ra1+ra2);
        pt2=at2*(1-et2.^2);
        v_pt2=sqrt(mu/pt2)*(1+et2);
        v_at2=sqrt(mu/pt2)*(1-et2);

        delta_v1_type2=abs(v_a1-v_at2);
        
        delta_v2_type2=abs(v_pt2-v_a2);
    end

    if (delta_v2_type2+delta_v1_type2)>( delta_v2_type1+delta_v1_type1)
         trasf=('trasferimento conveniente:da pericentro orbita 1 a pericentro orbita finale');
         delta_v1=delta_v1_type1;
         delta_v2=delta_v2_type1;
         theta_4=0;
         theta_5=0;
         a_t=at1;
         e_t=et1;
     else
         trasf= ('trasferimento conveniente: da apocentro orbita iniziale ad apocentro orbita finale');
         delta_v1=delta_v1_type2;
         delta_v2=delta_v2_type2;
         theta_4=pi;
         theta_5=pi;
         e_t=et2;
         a_t=at2;
     end
end

%Calcolo del delta_t della orbita di trasferimento (T/2)


delta_t=pi*sqrt((a_t.^3)/mu);   %mezzo periodo dell'orita di trasferimento




        




