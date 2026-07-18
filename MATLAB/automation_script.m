%% Task 7 & 10: Complete 10-Second Robot Soldering Automation Script
% Solves the scale misalignment by passing metric standard units (Meters and Radians)

clear; clc;

% 1. Define the 10-Second Time Milestones (seconds)
time_steps = [0.0,  2.0,  5.0,  6.0,  7.0,  8.5,  10.0];

% 2. Define Joint Targets at each milestone 
% SLIDER: Specified in millimeters (mm) for human readability, converted below
slider_mm = [0,   40,   60,   100,   100,   160,    180]; 

% REVOLUTE 1 & 2: Specified in degrees (deg) for human readability, converted below
rev1_deg  = [0,    0,   0,   40,   80,    0,    0]; 
rev2_deg  = [0,    0,  -35,  -10,  -30,    -20,    0]; 


% 3. Convert units explicitly to match Simscape Multibody standard defaults
slider_meters = slider_mm / 1000;  % Convert mm -> meters (Stops the 60m explosion!)
rev1_rad      = deg2rad(rev1_deg); % Convert deg -> radians
rev2_rad      = deg2rad(rev2_deg); % Convert deg -> radians


% 4. Interpolate discrete points into a high-resolution 100Hz simulation timeline
simTime = 0:0.01:10.0; % 0 to 10 seconds with a 10ms sampling rate

slider_profile = interp1(time_steps, slider_meters, simTime, 'linear')';
rev1_profile   = interp1(time_steps, rev1_rad,      simTime, 'linear')';
rev2_profile   = interp1(time_steps, rev2_rad,      simTime, 'linear')';


% 5. Format Data Structures for Simulink "From Workspace" Blocks [Time, Data]
slider_input = [simTime', slider_profile];
joint1_input = [simTime', rev1_profile];
joint2_input = [simTime', rev2_profile];


% 6. Plot the Reference Trajectories for Report Documentation
figure('Name', 'Robot Joint Trajectories', 'Color', 'w');

% Plot Slider Profile (Left Axis - Meters)
yyaxis left
plot(simTime, slider_profile * 1000, 'g-', 'LineWidth', 2.5);
ylabel('Slider Vertical Travel (mm)');
gca.YColor = [0 0.5 0]; 

% Plot Rotary Profiles (Right Axis - Degrees)
yyaxis right
plot(simTime, rad2deg(rev1_profile), 'b--', 'LineWidth', 2); hold on;
plot(simTime, rad2deg(rev2_profile), 'r-.', 'LineWidth', 2);
ylabel('Rotary Joint Angular Positions (Degrees)');
gca.YColor = 'k';

% Layout Customization
xlabel('Simulation Run Time (seconds)');
title('Multi-Axis Soldering Trajectory Profiles (10s Target Loop)');
legend('Slider (mm)', 'Revolute 1 Shoulder (\theta_1)', 'Revolute 2 Elbow (\theta_2)', 'Location', 'best');
grid on;


% 7. Load and Execute the Simulink Physics Engine Programmatically
model_name = 'group_5'; % Matches your exact open canvas namespace
if bdIsLoaded(model_name)
    open_system(model_name);

    % Hard-code simulation parameters directly to ensure synchronicity
    set_param(model_name, 'StopTime', '10.0'); 

    disp('Sending aligned spatial coordinates to joint actuators...');
    disp('Launching 10-second mechanics preview window...');
    sim(model_name); 
else
    error('Simulink model design file "%s" is not currently open on your screen.', model_name);
end