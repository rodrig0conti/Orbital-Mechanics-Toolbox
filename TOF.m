function [delta_t] = TOF(a_t,e_t,th1,th2,mu)
% Time of Flight (TOF)
% --------------------------------------
% Input arguments:
% a - semi-major axis [km]
% e - eccentricity [-]
% th1 - initial true anomaly [rad]
% th2 - final true anomaly [rad]
% mu - gravitational parameter [km^3/s^2]
%
% Output argument:
% delta_t - time of flight [s]
% --------------------------------------

% Eccentric anomaly calculation %

E_1=2*atan(sqrt((1-e_t)/(1+e_t))*tan(th1/2));
if th1>pi && th1<2*pi
    E_1=2*pi+E_1;
end

E_2=2*atan(sqrt((1-e_t)/(1+e_t))*tan(th2/2));
if th2>pi && th2< 2*pi
    E_2=2*pi+E_2;
end

% Time of Flight calculation
delta_t=sqrt((a_t.^3)/mu)*((E_2-E_1)-e_t*(sin(E_2)-sin(E_1)));

if th2<th1
    delta_t=delta_t+ 2*pi*sqrt(a_t^3 /mu);
end
end