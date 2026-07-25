# Orbital Mechanics Toolbox Software
<img width="661" height="491" alt="image" src="https://github.com/user-attachments/assets/37dc9e5d-f880-429b-b646-881921f7d4d3" />


This software provides a suite of Matlab functions for solving fundamental problems in orbital mechanics. Specifically, it allows users to:

-Model and calculate various types of orbits (e.g., circular, elliptical).

-Determine flight paths, time of flight, and fuel/propellant consumption for transferring a spacecraft between any two defined orbits and points.

-Optimize orbital transfer maneuvers based on different criteria, primarily focusing on minimization of Delta-V (ΔV) / fuel consumption. The toolbox specializes in calculating efficient transfers that involve simultaneous changes in orbital plane and shape, and reorientation of the orbit's axis within the plane.
# Requirements
To run this software, you will need:

-MATLAB (R2018a or newer recommended): The core code is written in the Matlab programming language and requires an installed license to execute.

-No specialized toolboxes are required, but ensure you can run basic Matlab scripts.

# List of functions and their purpose

bitangentTransfer.m

Calculates the optimal two-impulse bitangent transfer (Hohmann generalized) between two coplanar, elliptical orbits with aligned or opposite apsides. It returns the minimum total ΔV required, the time of flight, and the parameters of the transfer trajectory.

CambioPiano_Biellittico_completo.m

Calculates the optimal four-impulse bi-elliptic transfer to perform a combined change of orbital plane (inclination i and Right Ascension of the Ascending Node Ω) and change of orbit shape (semi-major axis a and eccentricity e). It minimizes the total ΔV by executing the plane change at the high-radius apoapse (r_max) of the transfer ellipse.

changeOrbitalPlane.m

Core function for plane change. Calculates the required  and the optimal True Anomaly () to perform a single-impulse change in orbital inclination () and RAAN (). This function is used by the bi-elliptic transfer for its critical maneuver.

changePericenterArg_f.m

Calculates the  required for a change in the Argument of Periapsis () using a two-impulse maneuver. This reorients the elliptical orbit's axis within its plane, necessary to align the apsides (pericenter/apocenter) of two orbits for an efficient bitangent transfer. It also determines if the eccentricity vectors are initially concordant or discordant (type).

perifocal_to_keplerian_parameters.m

The inverse of the Cartesian conversion. It takes the position () and velocity () vectors (Cartesian state) and computes the six Keplerian orbital elements (). Essential for analyzing orbital propagation or post-maneuver states.

keplerian_to_perifocal_parameters.m

Converts the six classical Keplerian orbital elements and the True Anomaly () into the Cartesian position () and velocity () vectors in the Geocentric Equatorial Inertial (ECI) reference frame. This is a fundamental coordinate transformation for plotting and simulation.

TOF.m

Calculates the Time of Flight () required to travel along an elliptical orbit segment between a starting True Anomaly () and a final True Anomaly () using Kepler's Equation.

Terra_3D.m

Visualization Context. Sets up a 3D figure, draws a sphere representing the Earth, and applies a map texture. This function is called before plotting any orbit (plotOrbit*) to provide the visual reference frame.

plotOrbit.m

Visualization Utility. Plots an orbit defined by Keplerian elements in a 3D figure (ECI frame). Used to visualize the full orbit or transfer trajectory.plotOrbit_iniziale.mSpecialized plotting function used to plot a trajectory and explicitly mark the starting point () with a marker.

plotOrbit_pericentro.m

Specialized plotting function used to plot an orbit and explicitly mark the Pericenter (point of closest approach) with a marker.plotOrbit_trasf.mSpecialized plotting function used to plot a transfer orbit segment and explicitly mark the Maneuver Initiation Point (), which is the start of the impulse, with a marker.

plotOrbit_ultimaman.m

Specialized plotting function used to plot a transfer segment, explicitly marking both the initial maneuver point () and the final maneuver point ( / end of segment). Useful for two-impulse transfers.

# Usage Instructions
To use the software, simply ensure all the .m function files are located in your current Matlab working directory.Example: Calculating a Combined Bi-elliptic Plane and Shape Change. This snippet demonstrates how to calculate the complex transfer, specifying the initial and final orbital parameters and the maximum altitude for the bi-elliptic transfer.

% Initial Orbit: LEO-type orbit
a_initial = 7000;    % Semi-major axis (km)
e_initial = 0.05;    % Eccentricity
i_initial = 30 * pi/180; % Inclination (rad)
Omega_initial = 0;   % RAAN (rad)
omega_initial = pi/2;% Argument of periapsis (rad)

% Final Orbit: Higher altitude, different plane
a_final = 10000;     % Semi-major axis (km)
e_final = 0.1;       % Eccentricity
i_final = 60 * pi/180;   % Inclination (rad)
Omega_final = pi/4;  % RAAN (rad)

% Maximum radius for the bi-elliptic transfer (r_max)
rmax_transfer = 50000; % (km) - High radius reduces Delta-V for plane change

[delta_v1, delta_v2, delta_v3, delta_v_total, a_t, a_t2, e_t, e_t2, time_of_flight, theta_start, theta_end, omega_biell, plane_change_angle] = CambioPiano_Biellittico_completo(a_initial, e_initial, i_initial, Omega_initial, omega_initial, a_final, e_final, i_final, Omega_final, rmax_transfer);

% Convert time of flight to days for readability
time_of_flight_days = time_of_flight / (3600 * 24);

fprintf('--- Bi-elliptic Plane Change Results ---\n');
fprintf('Required total Delta-V: %.4f km/s\n', delta_v_total);
fprintf('Plane Change Angle (alpha): %.2f degrees\n', plane_change_angle * 180/pi);
fprintf('Total Time of Flight (bi-elliptic): %.2f days\n', time_of_flight_days);
fprintf('Transfer Initial Impulse (dV1): %.4f km/s\n', delta_v1);
fprintf('Plane Change Impulse (dV3): %.4f km/s\n', delta_v3);

# Sample Output and Visualization
The functions can be used as building blocks to generate detailed plots of the transfer trajectory and provide clear numerical outputs for critical mission parameters.
