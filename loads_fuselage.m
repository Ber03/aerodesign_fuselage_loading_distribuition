%% Load distribution along the fuselage

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    This script calculates distributed loads along the fuselage length. The considered 
    loads are the:
    - Surface's aerodynamic and inertia;
    - Engine's thrust and inertia;
    - Aux landing gear soil reaction and inertia.

    The coordinate system is oriented as:
        - 'x' axis along the fuselage length of the aircraft (pointing from nose to tail);
        - 'y' axis along wingspan of the main wing (pointing left to right looking to the nose);
        - 'z' axis from upwards to downwards (top to bottom).
%}

% References:
%{

%}


%% Clear all

clear;
close all;
clc;


%% Inputs of files and script conditions

save_case = 1;

%------------------------------------------------------------------------------------------------------------------------------
% Files names for import:

data_loads_ext_filename = "data_loads_ext.mat";
data_body_filename = "data_fullbody_accel.mat";

data_PropGeo_filename = "data_elements_PropGeo.mat";

data_loads_trans_surf_filename = "loads_trans_surfaces.mat";
data_loads_trans_eng_filename = "loads_trans_engine.mat";
data_loads_trans_tdpa_filename = "loads_trans_tdpa.mat";

%------------------------------------------------------------------------------------------------------------------------------
% Files names for export:


%% Inputs of data


%% Data loading

load(data_loads_ext_filename, "att_ang", "omega", 'F_tdpp_r', 'F_tdpp_l')
load(data_body_filename, "a_CGt", "alpha");

load(data_PropGeo_filename, 'm_fus', 'Im_fus', 'r_CGfus_CGt', 'r_CGfus_Ofus', ...
    'r_Osurf_Ofus', 'r_Oeng_Ofus', 'r_Otdpa_Ofus', 'r_Ltdpp_r_Ofus', 'r_Ltdpp_l_Ofus')

load(data_loads_trans_surf_filename, 'F_trans_surf', 'M_trans_surf');
load(data_loads_trans_eng_filename, 'F_trans_eng', 'M_trans_eng');
load(data_loads_trans_tdpa_filename, 'F_trans_tdpa', 'M_trans_tdpa');


%% Attribution

cond_numb = size(a_CGt,1);

%------------------------------------------------------------------------------------------------------------------------------
% Weight load:

W_fus = 9.81*m_fus.*[ sind(att_ang) , zeros(cond_numb,1) , cosd(att_ang) ];   % Weight of the engine in the axes [N]


%% Calculations

%------------------------------------------------------------------------------------------------------------------------------
% Equivalent linear acceleration on the fuselage's CG:

a_tan = zeros(cond_numb,3);
for i = 1:cond_numb
    a_tan(i,:) = cross( alpha(i,:) , r_CGfus_CGt );
end

a_rad = zeros(cond_numb,3);
for i = 1:cond_numb
    a_rad(i,:) = cross( omega(i,:) , cross( omega(i,:) , r_CGfus_CGt ) );
end

a_CGfus = a_CGt + a_tan + a_rad;

%------------------------------------------------------------------------------------------------------------------------------
% Sum of forces error:

sum_F_error = m_fus.*a_CGfus - ( W_fus + F_trans_surf + F_trans_eng + F_trans_tdpa + F_tdpp_r + F_tdpp_l );

%------------------------------------------------------------------------------------------------------------------------------
% Sum of moments error:

sum_M_error = zeros(cond_numb,3);
for i = 1:cond_numb
    I_alpha_fus = ( Im_fus * alpha(i,:)' )';
    I_omega_fus = ( Im_fus * omega(i,:)' )';
    gyro_fus = cross( omega(i,:) , I_omega_fus );

    sum_M_error(i,:) = I_alpha_fus + gyro_fus + cross(r_CGfus_Ofus,m_fus.*a_CGfus(i,:)) - ( cross(r_CGfus_Ofus,W_fus(i,:)) + ...
        cross(r_Ltdpp_r_Ofus,F_tdpp_r(i,:)) + cross(r_Ltdpp_l_Ofus,F_tdpp_l(i,:)) + ...
        cross(r_Otdpa_Ofus,F_trans_tdpa(i,:)) + M_trans_tdpa(i,:) + ...
        cross(r_Oeng_Ofus,F_trans_eng(i,:)) + M_trans_eng(i,:) + ...
        cross(r_Osurf_Ofus,F_trans_surf(i,:)) + M_trans_surf(i,:) );
end


%% Print 

fprintf('%-12s %-12s %-12s\n', 'F_x', 'F_y', 'F_z');
fprintf('%s\n', repmat('-', 1, 36));
fprintf('%-12.5f %-12.5f %-12.5f \n\n', sum_F_error');

fprintf("\n\n")

fprintf('%-14s %-14s %-14s\n', 'M_x', 'M_y', 'M_z');
fprintf('%s\n', repmat('-', 1, 36));
fprintf('%-14.4f %-14.4f %-14.4f \n\n', sum_M_error');