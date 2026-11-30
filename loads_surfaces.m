%% Load transference from surfaces to fuselage

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    This script calculates the equivalent forces acting on the surface's
    fixation in the fuselage. The considered loads are the aerodynamic and
    inertial (linear and angular).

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


%% Inputs of files and script conditions

save_case = 1;

%------------------------------------------------------------------------------------------------------------------------------
% Files names and directories:

data_surf_filename = "data_elements_PropGeo.mat";
data_loads_ext_filename = "data_loads_ext.mat";
data_body_filename = "data_fullbody_accel.mat";

save_loads_filename = "loads_trans_surfaces.mat";



%% Inputs of data


%% Data loading

load(data_surf_filename , 'm_surf', 'Im_surf', 'r_CGsurf_Osurf', 'r_CGsurf_CGt', ...
    'r_w_Osurf', 'r_eh_Osurf', 'r_ev_Osurf')
load(data_body_filename, "a_CGt", "alpha");
load(data_loads_ext_filename, "att_ang", "omega", "F_w", "M_w", "F_eh", "M_eh", "F_ev", "M_ev");


%% Attribution

cond_numb = size(a_CGt,1);

%------------------------------------------------------------------------------------------------------------------------------
% Weight load:

W_surf = 9.81*m_surf.*[ sind(att_ang) , zeros(cond_numb,1) , cosd(att_ang) ];   % Weight of the surfaces in the origin axes [N]


%% Calculations

%------------------------------------------------------------------------------------------------------------------------------
% Equivalent linear acceleration on the surface's CG:

a_tan = zeros(cond_numb,3);
for i = 1:cond_numb
    a_tan(i,:) = cross( alpha(i,:) , r_CGsurf_CGt );
end

a_rad = zeros(cond_numb,3);
for i = 1:cond_numb
    a_rad(i,:) = cross( omega(i,:) , cross( omega(i,:) , r_CGsurf_CGt ) );
end

a_CGsurf = a_CGt + a_tan + a_rad;

%------------------------------------------------------------------------------------------------------------------------------
% Total forces on the supports:

F_trans_surf = m_surf.*a_CGsurf - (F_w + F_eh + F_ev + W_surf);

%------------------------------------------------------------------------------------------------------------------------------
% Sum of aerodynamics and inertial moments:

M_trans_surf = zeros(cond_numb,3);
% for i = 1:cond_numb
%     M_trans_surf(i,:) = Im_surf.*alpha(i,:) + cross( r_CGsurf_Osurf , m_surf.*a_CGsurf(i,:) ) - ( cross( r_CGsurf_Osurf , W_surf(i,:) ) + ...
%         cross( r_w_Osurf , F_w(i,:) ) + M_w(i,:) + ... 
%         cross( r_eh_Osurf , F_eh(i,:) ) + M_eh(i,:) + cross( r_ev_Osurf , F_ev(i,:) ) + M_ev(i,:) );
% end
for i = 1:cond_numb
    I_alpha_surf = ( Im_surf * alpha(i,:)' )';

    I_omega_surf = ( Im_surf * omega(i,:)' )';
    gyro_surf = cross( omega(i,:) , I_omega_surf );

    M_trans_surf(i,:) = I_alpha_surf + gyro_surf + cross( r_CGsurf_Osurf , m_surf.*a_CGsurf(i,:) ) - ( cross( r_CGsurf_Osurf , W_surf(i,:) ) + ...
        cross( r_w_Osurf , F_w(i,:) ) + M_w(i,:) + ... 
        cross( r_eh_Osurf , F_eh(i,:) ) + M_eh(i,:) + cross( r_ev_Osurf , F_ev(i,:) ) + M_ev(i,:) );
end

%------------------------------------------------------------------------------------------------------------------------------
% Inversion of the direction of the loads (fuselage on surface to surface on fuselage):

F_trans_surf = -F_trans_surf;
M_trans_surf = -M_trans_surf;


%% Save

if save_case == 1
    save(save_loads_filename, '-v7.3', 'F_trans_surf', 'M_trans_surf');
end