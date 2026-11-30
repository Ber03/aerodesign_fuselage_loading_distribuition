%% Full body dynamics of AeroDesign aircraft

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    This script calculates the linear and angular accelerations of a aircraft in different 
    loading conditions (ground maneuver, take-off, leveled and maneuver flight 
    and landing).

    The coordinate system is oriented as:
        - 'x' axis along the fuselage length of the aircraft (pointing from nose to tail);
        - 'y' axis along wingspan of the main wing (pointing left to right
        looking to the nose);
        - 'z' axis from upwards to downwards (top to bottom).
%}

% References:
%{

%}


%% Clear all

clear;
close all;
clc;



%% Inputs of files

save_case = 1;

%------------------------------------------------------------------------------------------------------------------------------
% Files names and directories:

data_loads_filename = "loads.csv";
data_fullbody_filename = "data_fullbody_PropGeo.mat";

save_body_filename = "data_fullbody_accel.mat";
save_loads_ext_filename = "data_loads_ext.mat";


%% Inputs of data

%------------------------------------------------------------------------------------------------------------------------------
% Other important geometry:

phi_eng = 15;                   % Tilt angle of the engine [deg]


%% Data loading

loads_cond = readtable(data_loads_filename,"ReadVariableNames",true);
load(data_fullbody_filename, 'm_t', 'Im_t', 'r_w_CGt', 'r_eh_CGt', 'r_ev_CGt', ...
    'r_Leng_CGt', 'r_Ltdpa_CGt', 'r_Ltdpp_r_CGt', 'r_Ltdpp_l_CGt')


%% Attribution

cond_numb = size(loads_cond,1);

%------------------------------------------------------------------------------------------------------------------------------
% Angles:

cond_desc = loads_cond{:,"Desc"};                         % Attack angle of the aircraft [degree]

%------------------------------------------------------------------------------------------------------------------------------
% Angles:

att_ang = loads_cond{:,"att_ang"};                         % Attack angle of the aircraft [degree]

%------------------------------------------------------------------------------------------------------------------------------
% Velocities:

v = loads_cond{:,"V"};                                                          % Aircraft linear speed [m/s]
omega = [ zeros(cond_numb,1) , loads_cond{:,"w_y"} , zeros(cond_numb,1) ];      % Aircraft angular speed [m/s]

%------------------------------------------------------------------------------------------------------------------------------
% Weight load:

Wt = 9.81*m_t.*[ sind(att_ang) , zeros(cond_numb,1) , cosd(att_ang) ];   % Weight of the aircraft in its axes [N]

%------------------------------------------------------------------------------------------------------------------------------
% Engine loads:

F_eng = [ -loads_cond{:,"Ft_eng"}.*cosd(phi_eng) , zeros(cond_numb,1) , -loads_cond{:,"Ft_eng"}.*sind(phi_eng) ];
M_eng = [ -loads_cond{:,"Mt_eng"}.*cosd(phi_eng) , zeros(cond_numb,1) , -loads_cond{:,"Mt_eng"}.*sind(phi_eng) ];

%------------------------------------------------------------------------------------------------------------------------------
% Auxiliary landing gear loads:

F_tdpa = [ loads_cond{:,"F_H_tdpa"} , loads_cond{:,"F_L_tdpa"} , -loads_cond{:,"F_V_tdpa"} ]; 

%------------------------------------------------------------------------------------------------------------------------------
% Main landing gear loads:

F_tdpp_r = [ loads_cond{:,"F_H_tdpp_d"}.*cosd(att_ang) - loads_cond{:,"F_V_tdpp_d"}.*sind(att_ang) , ... 
    loads_cond{:,"F_L_tdpp_d"} , ... 
    - loads_cond{:,"F_H_tdpp_d"}.*sind(att_ang) - loads_cond{:,"F_V_tdpp_d"}.*cosd(att_ang) ]; 

F_tdpp_l = [ loads_cond{:,"F_H_tdpp_e"}.*cosd(att_ang) - loads_cond{:,"F_V_tdpp_e"}.*sind(att_ang) , ... 
    loads_cond{:,"F_L_tdpp_e"} , ... 
    - loads_cond{:,"F_H_tdpp_e"}.*sind(att_ang) - loads_cond{:,"F_V_tdpp_e"}.*cosd(att_ang) ]; 

%------------------------------------------------------------------------------------------------------------------------------
% Aerodynamic loads:

% Forces of the aircraft's wing [N]:
F_w = [ -loads_cond{:,"L_w"}.*sind(att_ang) + loads_cond{:,"D_w"}.*cosd(att_ang) , ...
    zeros(cond_numb,1) , ...
    -loads_cond{:,"L_w"}.*cosd(att_ang) - loads_cond{:,"D_w"}.*sind(att_ang) ];      
% Moment of the aircraft's wing at its CA [N*mm]:
M_w = [ -loads_cond{:,"M_wx"}.*cosd(att_ang) , ...
    -loads_cond{:,"M_wy"} , ...
    loads_cond{:,"M_wx"}.*sind(att_ang)];                   

% Forces of the aircraft's H-stab [N]:
F_eh = [ -loads_cond{:,"L_eh"}.*sind(att_ang) + loads_cond{:,"D_eh"}.*cosd(att_ang) , ...
    zeros(cond_numb,1), ...
    -loads_cond{:,"L_eh"}.*cosd(att_ang) - loads_cond{:,"D_eh"}.*sind(att_ang) ];
% Moment of the aircraft's H-stab at its CA [N*mm]:
M_eh = [ zeros(cond_numb,1) , -loads_cond{:,"M_eh"} , zeros(cond_numb,1) ];

% Forces of the aircraft's V-stab [N]:
F_ev = [ loads_cond{:,"D_eh"}.*cosd(att_ang) , ...
    loads_cond{:,"L_ev"}, ...
    -loads_cond{:,"D_eh"}.*sind(att_ang) ];
% Moment of the aircraft's H-stab at its CA [N*mm]:
M_ev = [ -loads_cond{:,"M_ev"}.*sind(att_ang) , zeros(cond_numb,1) , -loads_cond{:,"M_ev"}.*cosd(att_ang)];


%% Calculations

%------------------------------------------------------------------------------------------------------------------------------
% Linear acceleration:

a_CGt = (Wt + F_eng + F_tdpa + F_tdpp_r + F_tdpp_l + F_w + F_eh + F_ev)./m_t;

%------------------------------------------------------------------------------------------------------------------------------
% Angular acceleration:

alpha = zeros(cond_numb,3);
sum_M = zeros(cond_numb,3);
% for i = 1:cond_numb
%     M_tot_i = cross(r_Leng_CGt,F_eng(i,:)) + M_eng(i,:) + ...
%         cross(r_Ltdpa_CGt,F_tdpa(i,:)) + cross(r_Ltdpp_r_CGt,F_tdpp_r(i,:)) + cross(r_Ltdpp_l_CGt,F_tdpp_l(i,:)) + ...
%         cross(r_w_CGt,F_w(i,:)) + M_w(i,:) + cross(r_eh_CGt,F_eh(i,:)) + M_eh(i,:) + cross(r_ev_CGt,F_ev(i,:)) + M_ev(i,:);
% 
%     alpha(i,:) = ( Im_t \ M_tot_i' )';
% end
for i = 1:cond_numb

    sum_M(i,:) = cross(r_Leng_CGt, F_eng(i,:)) + M_eng(i,:) + ...
        cross(r_Ltdpa_CGt, F_tdpa(i,:)) + cross(r_Ltdpp_r_CGt, F_tdpp_r(i,:)) + cross(r_Ltdpp_l_CGt, F_tdpp_l(i,:)) + ...
        cross(r_w_CGt, F_w(i,:)) + M_w(i,:) + cross(r_eh_CGt, F_eh(i,:)) + M_eh(i,:) + cross(r_ev_CGt, F_ev(i,:)) + M_ev(i,:);
    
    I_omega_global = ( Im_t * omega(i,:)' )';
    gyro_global = cross( omega(i,:) , I_omega_global );

    alpha(i,:) = ( Im_t \ (sum_M(i,:) - gyro_global)' )';
    
end

%% Printing

disp(a_CGt)
disp(alpha)


%% Save


%{ 
    Save a table with the accelerations of each condition as bellow:
         a_x   a_y   a_z   alpha_x   alpha_y   alpha_z
    1
    2   
    ...
    n
%}
if save_case == 1
    save(save_body_filename, '-v7.3', 'a_CGt', 'alpha');
    save(save_loads_ext_filename, '-v7.3', 'cond_desc', 'att_ang', 'omega', 'F_eng', 'M_eng', 'F_tdpa', 'F_tdpp_r', 'F_tdpp_l', ...
        'F_w', 'M_w', 'F_eh', 'M_eh', 'F_ev', 'M_ev');
end