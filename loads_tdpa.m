%% Load transference from auxiliary landing gear to fuselage

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    This script calculates the equivalent forces acting on the auxiliary landing gear
    fixation in the fuselage. The considered loads are the reactions of the soil and 
    inertial (linear and angular).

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
% Files names and directories:

data_tdpa_filename = "data_elements_PropGeo.mat";
data_loads_ext_filename = "data_loads_ext.mat";
data_body_filename = "data_fullbody_accel.mat";

save_loads_filename = "loads_trans_tdpa.mat";


%% Inputs of data


%% Data loading

load(data_tdpa_filename , 'm_tdpa', 'Im_tdpa', 'r_CGtdpa_Otdpa', 'r_CGtdpa_CGt', 'r_Ltdpa_Otdpa')
load(data_body_filename, "a_CGt", "alpha");
load(data_loads_ext_filename, "att_ang", "omega", "F_tdpa");



%% Attribution

cond_numb = size(a_CGt,1);

%------------------------------------------------------------------------------------------------------------------------------
% Weight load:

W_tdpa = 9.81*m_tdpa.*[ sind(att_ang) , zeros(cond_numb,1) , cosd(att_ang) ];   % Weight of the engine in the axes [N]


%% Calculations

%------------------------------------------------------------------------------------------------------------------------------
% Equivalent linear acceleration on the tdpa's CG:

% Tangential acceleration (correct mm/s^2 to m/s^2 with: 1m/1000mm):
a_tan = zeros(cond_numb,3);
for i = 1:cond_numb
    a_tan(i,:) = cross( alpha(i,:) , r_CGtdpa_CGt );
end

% Normal acceleration (correct mm/s^2 to m/s^2 with: 1m/1000mm):
a_rad = zeros(cond_numb,3);
for i = 1:cond_numb
    a_rad(i,:) = cross( omega(i,:) , cross( omega(i,:) , r_CGtdpa_CGt ) );
end

a_CGtdpa = a_CGt + a_tan + a_rad;

%------------------------------------------------------------------------------------------------------------------------------
% Forces on the tdpa's fixation:

F_trans_tdpa = m_tdpa.*a_CGtdpa - (F_tdpa + W_tdpa);

%------------------------------------------------------------------------------------------------------------------------------
% Moments on the tdpa's fixation:

M_trans_tdpa = zeros(cond_numb,3);
% for i = 1:cond_numb
%     M_trans_tdpa(i,:) = Im_tdpa.*alpha(i,:) + cross( r_CGtdpa_Otdpa , m_tdpa.*a_CGtdpa(i,:) ) - ...
        % ( cross( r_CGtdpa_Otdpa , W_tdpa(i,:) ) + cross( r_Ltdpa_Otdpa , F_tdpa(i,:) ) ) ;
% end
for i = 1:cond_numb
    I_alpha_tdpa = ( Im_tdpa * alpha(i,:)' )';

    I_omega_tdpa = ( Im_tdpa * omega(i,:)' )';
    gyro_tdpa = cross( omega(i,:) , I_omega_tdpa );

    M_trans_tdpa(i,:) = I_alpha_tdpa + gyro_tdpa + cross( r_CGtdpa_Otdpa , m_tdpa.*a_CGtdpa(i,:) ) - ...
        ( cross( r_CGtdpa_Otdpa , W_tdpa(i,:) ) + cross( r_Ltdpa_Otdpa , F_tdpa(i,:) ) ) ;
end

%------------------------------------------------------------------------------------------------------------------------------
% Inversion of the direction of the loads (fuselage on tdpa to tdpa on fuselage):

F_trans_tdpa = -F_trans_tdpa;
M_trans_tdpa = -M_trans_tdpa;


%% Save

if save_case == 1
    save(save_loads_filename, '-v7.3', 'F_trans_tdpa', 'M_trans_tdpa');
end