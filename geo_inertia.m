%% Geometrical and Inertial properties inputs and calculations

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    This script analyses the geometry, mass, and inertial properties of a
    AeroDesign aircraft.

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

save_fullbody_filename = "data_fullbody_PropGeo.mat";
save_filename_fus = "data_fuselage_PropGeo.mat";
save_filename_surf = "data_surfaces_PropGeo.mat";
save_filename_eng = "data_engine_PropGeo.mat";
save_filename_tdpa = "data_tdpa_PropGeo.mat";
save_filename_tdpp = "data_tdpp_PropGeo.mat";

save_elements_filename = "data_elements_PropGeo.mat";


%% Inputs of data

%------------------------------------------------------------------------------------------------------------------------------
% Payload mass:

m_pl_R = 1.8;            % Payload on the right side of the aircraft [kg]
m_pl_L = m_pl_R;          % Payload on the left side of the aircraft [kg]

%------------------------------------------------------------------------------------------------------------------------------
% Fuselage:

% Mass:
m_fus = 9.2140;         % Fuselage mass considering the full payload [kg]
Im_fus = [67766490.45, 57884.34 , 5213046.66 ;
        57884.34 , 104035481.36 , -3923.28 ;
        5213046.66 , 3923.28 , 151817965.99].*1e-9;   % Fuselage inertia on its CG (g/mm^2 original) [kg*m^2]
r_CGfus_Ofus = [156.12, 0, -52.05]./1000;                             % Position of fuselage CG in relation to its origin [mm]

% Elements positions in relation to the fuselage:
r_Osurf_Ofus = [ 166 , 0 , -81 ]./1000;           % Position of the surfaces origin in relation to the fuselage origin [m]
r_Oeng_Ofus = [-54.79, 0, -144.7]./1000;          % Position of the engine origin in relation to the fuselage origin [m]
r_Otdpa_Ofus = [ -2.5 , 0 , -68.99 ]./1000;       % Position of Aux. landing gear's origin in relation to the fuselage origin [m]

%------------------------------------------------------------------------------------------------------------------------------
% Surfaces:

% Mass:
m_surf = 0.91453;                                   % Surfaces mass [kg]
Im_surf = [107899446.45 , 36073.89 , -9304890.47 ;
        36073.89 , 86498550.01 , -4454.90 ;
        -9304890.47 , -4454.90 , 190016203.71].*1e-9;     % Surface's inertia on its CG (g/mm^2 original) [kg*m^2]
r_CGsurf_Osurf = [ 194.17 , 0 , -153.52 ]./1000;          % Position of surface's CG in relation to its origin [m]

% Loading positions:
r_w_Osurf = [ (83.3 - 77.66) , 0 , -125.99 ]./1000;         % Position of wing's CA (position of loads) in relation to surface's origin [m]
r_eh_Osurf = [ (47.5 + 801.26) , 0 , -213.44 ]./1000;          % Position of H-stab's CA (position of loads) in relation to surface's origin [m]
r_ev_Osurf = [ (71.9 + 671.81) , 0 , (-90 -204.79) ]./1000;    % Position of V-stab's CA (position of loads) in relation to surface's origin [m]

%------------------------------------------------------------------------------------------------------------------------------
% Engine:

% Mass:
m_eng = 0.364;                      % Engine mass [kg]
Im_eng = [567636.09 , 59662.20 , -45939.51 ;
        59662.20 , 484985.24 , -222644.64 ;
        -45939.51 , -222644.64 , 408499.86].*1e-9;      % Engine's inertia on its CG (g/mm^2 original) [kg*m^2]
r_CGeng_Oeng = [-37.62, 0, -10.08]./1000;                     % Position of engine's CG in relation to its origin [m]

% Loading positions:
r_Leng_Oeng = [ -69.89 , 0 , -18.88 ]./1000;           % Position of engine propeller (position of loads) in relation origin [m]

%------------------------------------------------------------------------------------------------------------------------------
% Auxiliary landing gear:

% Mass:
m_tdpa = 0.08744;                   % Aux. landing gear mass [kg]
Im_tdpa = [167098.57 , 41.92 , -57894.42 ;
        41.92 , 196681.29 , 243.52 ;
        -57894.42 , 243.52 , 39223.65].*1e-9;      % Aux. landing gear's inertia on its CG [kg*m^2]
r_CGtdpa_Otdpa = [-35.94, 0, 50.52]./1000;                    % Position of Aux. landing gear's CG in relation to its origin [m]

% Loading positions:
r_Ltdpa_Otdpa = [ -56.06 , 0 , 144.87 ]./1000;           % Position of Aux. landing gear loads in relation to its origin [m]

%------------------------------------------------------------------------------------------------------------------------------
% Main landing gear:

% Mass:

% Loading positions:
r_Ltdpp_r_Ofus = [ 217 , 125 , 36.99 ]./1000;           % Position of main landing gear loads in relation to its origin [m]
r_Ltdpp_l_Ofus = [ 217 , -125 , 36.99 ]./1000;           % Position of main landing gear loads in relation to its origin [m]


%% Calculations

%------------------------------------------------------------------------------------------------------------------------------
% Positions:

% Elements in relation to fuselage origin:
r_CGsurf_Ofus = r_CGsurf_Osurf + r_Osurf_Ofus;
r_CGeng_Ofus = r_CGeng_Oeng + r_Oeng_Ofus;
r_CGtdpa_Ofus = r_CGtdpa_Otdpa + r_Otdpa_Ofus;

% Full aircraft in relation to fuselage origin:
m_t = m_fus + m_surf + m_eng + m_tdpa;
r_CGt_Ofus = (m_fus.*r_CGfus_Ofus + m_surf.*r_CGsurf_Ofus + m_eng.*r_CGeng_Ofus + m_tdpa.*r_CGtdpa_Ofus)./m_t;

% Elements in relation to full CG: 
r_CGfus_CGt = r_CGfus_Ofus - r_CGt_Ofus;
r_CGsurf_CGt = r_CGsurf_Ofus - r_CGt_Ofus;
r_CGeng_CGt = r_CGeng_Ofus - r_CGt_Ofus;
r_CGtdpa_CGt = r_CGtdpa_Ofus - r_CGt_Ofus;

% Loading points in relation to full CG: 
r_w_CGt  = (r_w_Osurf + r_Osurf_Ofus) - r_CGt_Ofus;
r_eh_CGt  = (r_eh_Osurf + r_Osurf_Ofus) - r_CGt_Ofus;
r_ev_CGt  = (r_ev_Osurf + r_Osurf_Ofus) - r_CGt_Ofus;
r_Leng_CGt = (r_Leng_Oeng + r_Oeng_Ofus) - r_CGt_Ofus;
r_Ltdpa_CGt = (r_Ltdpa_Otdpa + r_Otdpa_Ofus) - r_CGt_Ofus;
r_Ltdpp_r_CGt = r_Ltdpp_r_Ofus - r_CGt_Ofus;
r_Ltdpp_l_CGt = r_Ltdpp_l_Ofus - r_CGt_Ofus;

sum_static_moment = m_fus*r_CGfus_CGt + m_surf*r_CGsurf_CGt + m_eng*r_CGeng_CGt + m_tdpa*r_CGtdpa_CGt;

%------------------------------------------------------------------------------------------------------------------------------
% Total inertia:

% Im_t_x = (Im_fus(1) + m_fus*(r_CGfus_CGt(2)^2 + r_CGfus_CGt(3)^2)) + ...
%     (Im_surf(1) + m_surf*(r_CGsurf_CGt(2)^2 + r_CGsurf_CGt(3)^2)) + ...
%     (Im_eng(1) + m_eng*(r_CGeng_CGt(2)^2 + r_CGeng_CGt(3)^2)) + ...
%     (Im_tdpa(1) + m_tdpa*(r_CGtdpa_CGt(2)^2 + r_CGtdpa_CGt(3)^2));
% 
% Im_t_y = (Im_fus(2) + m_fus*(r_CGfus_CGt(1)^2 + r_CGfus_CGt(3)^2)) + ...
%     (Im_surf(2) + m_surf*(r_CGsurf_CGt(1)^2 + r_CGsurf_CGt(3)^2)) + ...
%     (Im_eng(2) + m_eng*(r_CGeng_CGt(1)^2 + r_CGeng_CGt(3)^2)) + ...
%     (Im_tdpa(2) + m_tdpa*(r_CGtdpa_CGt(1)^2 + r_CGtdpa_CGt(3)^2));
% 
% Im_t_z = (Im_fus(3) + m_fus*(r_CGfus_CGt(2)^2 + r_CGfus_CGt(1)^2)) + ...
%     (Im_surf(3) + m_surf*(r_CGsurf_CGt(2)^2 + r_CGsurf_CGt(1)^2)) + ...
%     (Im_eng(3) + m_eng*(r_CGeng_CGt(2)^2 + r_CGeng_CGt(1)^2)) + ...
%     (Im_tdpa(3) + m_tdpa*(r_CGtdpa_CGt(2)^2 + r_CGtdpa_CGt(1)^2));
% 
% Im_t_xz = m_fus*(r_CGfus_CGt(1) * r_CGfus_CGt(3)) + ...
%     m_surf*(r_CGsurf_CGt(1) * r_CGsurf_CGt(3)) + ...
%     m_eng*(r_CGeng_CGt(1) * r_CGeng_CGt(3)) + ...
%     m_tdpa*(r_CGtdpa_CGt(1) * r_CGtdpa_CGt(3));
% 
% Im_t = [Im_t_x , 0 , -Im_t_xz ; 
%     0 , Im_t_y , 0 ;
%     -Im_t_xz, 0 , Im_t_z ];

calc_steiner = @(I_loc, m, r) I_loc + m .* [ (r(2)^2 + r(3)^2), -r(1)*r(2), -r(1)*r(3);
                                            -r(1)*r(2), (r(1)^2 + r(3)^2), -r(2)*r(3);
                                            -r(1)*r(3), -r(2)*r(3), (r(1)^2 + r(2)^2) ];

Im_t = calc_steiner(Im_fus, m_fus, r_CGfus_CGt) + ...
    calc_steiner(Im_surf, m_surf, r_CGsurf_CGt) + ...
    calc_steiner(Im_eng, m_eng, r_CGeng_CGt) + ...
    calc_steiner(Im_tdpa, m_tdpa, r_CGtdpa_CGt);


%% Print

fprintf('------------------------------------------------------------------------ \n');
fprintf('- Full aircraft properties: \n\n');

fprintf('Error (must be ~0): \n');
fprintf('X: %4.8f | Y: %4.8f | Z: %4.8f \n\n', sum_static_moment);

fprintf('Total mass (m_t): %.4f [kg] \n\n', m_t);

fprintf('Global CG position (r_CGt_Ofus) [m]: \n');
fprintf('X: %4.4f | Y: %4.4f | Z: %4.4f \n\n', r_CGt_Ofus);

fprintf('Global inertia (I_mt) [kg*m^2]: \n');
fprintf('  |    X    |    Y    |    Z    | \n');
disp(Im_t)
% for i = 1:3
%     fprintf('%.4f | %.4f | %.4f \n', Im_t(i,1), Im_t(i,2), Im_t(i,3));
% end

fprintf("\n\n")

fprintf('------------------------------------------------------------------------ \n');
fprintf('- Loading positions en relation to total CG: \n\n');

fprintf('Position of the wing loads (r_w_CGt) [m]: \n');
fprintf('X: %4.4f | Y: %4.4f | Z: %4.4f \n\n', r_w_CGt);

fprintf('Position of the H-stab loads (r_eh_CGt) [m]: \n');
fprintf('X: %4.4f | Y: %4.4f | Z: %4.4f \n\n', r_eh_CGt);

fprintf('Position of the V-stab loads (r_ev_CGt) [m]: \n');
fprintf('X: %4.4f | Y: %4.4f | Z: %4.4f \n\n', r_ev_CGt);

fprintf('Position of the engine loads (r_Leng_CGt) [m]: \n');
fprintf('X: %4.4f | Y: %4.4f | Z: %4.4f \n\n', r_Leng_CGt);

fprintf('Position of the auxiliary landing gear loads (r_Ltdpa_CGt) [m]: \n');
fprintf('X: %4.4f | Y: %4.4f | Z: %4.4f \n\n', r_Ltdpa_CGt);

fprintf('Position of the right main landing gear loads (r_Ltdpp_r_CGt) [m]: \n');
fprintf('X: %4.4f | Y: %4.4f | Z: %4.4f \n\n', r_Ltdpp_r_CGt);

fprintf('Position of the left main landing gear loads (r_Ltdpp_l_CGt) [m]: \n');
fprintf('X: %4.4f | Y: %4.4f | Z: %4.4f \n\n\n', r_Ltdpp_l_CGt);


%% Save

if save_case == 1
    save(save_fullbody_filename, '-v7.3', 'm_t', 'Im_t', 'r_w_CGt', 'r_eh_CGt', 'r_ev_CGt', ...
        'r_Leng_CGt', 'r_Ltdpa_CGt', 'r_Ltdpp_r_CGt', 'r_Ltdpp_l_CGt');
    save(save_elements_filename, '-v7.3', ...
        'm_pl_R', 'm_pl_L', ...
        'm_fus', 'Im_fus', 'r_CGfus_Ofus', 'r_CGfus_CGt', ...
        'm_surf', 'Im_surf', 'r_CGsurf_Osurf', 'r_CGsurf_CGt', 'r_w_Osurf', 'r_eh_Osurf', 'r_ev_Osurf', 'r_Osurf_Ofus', ...
        'm_eng', 'Im_eng', 'r_CGeng_Oeng', 'r_CGeng_CGt', 'r_Leng_Oeng', 'r_Oeng_Ofus', ...
        'm_tdpa', 'Im_tdpa', 'r_CGtdpa_Otdpa', 'r_CGtdpa_CGt', 'r_Ltdpa_Otdpa', 'r_Otdpa_Ofus', ...
        'r_Ltdpp_r_Ofus', 'r_Ltdpp_l_Ofus')
end