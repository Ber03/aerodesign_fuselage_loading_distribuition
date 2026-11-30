%% Load distribution along the fuselage

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    This script calculates distributed loads along the fuselage length. The considered 
    loads are the:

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

save_fus_filename = "dist_loads_fuselage.mat";


%% Inputs of data

%------------------------------------------------------------------------------------------------------------------------------
% Resolution:

N_nodes = 80;

%------------------------------------------------------------------------------------------------------------------------------
% Fuselage:

L_fus = 547.31/1000;

x_nose_Ofus = -69/1000;
x_tail_Ofus = 547.31/1000;
r_fus_nose_Ofus = [-69 , 0 , -53.5 ]/1000;
r_fus_tail_Ofus = [ 547.31 - 69 , 0 , -53.5 ]/1000;


%% Data loading

load(data_loads_ext_filename, "att_ang", "omega", 'F_tdpp_r', 'F_tdpp_l')
load(data_body_filename, "a_CGt", "alpha");

load(data_PropGeo_filename, 'm_pl_R', 'm_fus', 'Im_fus', 'r_CGfus_CGt', 'r_CGfus_Ofus', ...
    'r_Osurf_Ofus', 'r_Oeng_Ofus', 'r_Otdpa_Ofus', 'r_Ltdpp_r_Ofus', 'r_Ltdpp_l_Ofus')

load(data_loads_trans_surf_filename, 'F_trans_surf', 'M_trans_surf');
load(data_loads_trans_eng_filename, 'F_trans_eng', 'M_trans_eng');
load(data_loads_trans_tdpa_filename, 'F_trans_tdpa', 'M_trans_tdpa');


%% Attribution

cond_numb = size(a_CGt,1);

%------------------------------------------------------------------------------------------------------------------------------
% Positions:

r_CGt_Ofus = r_CGfus_Ofus - r_CGfus_CGt;


%% Calculations

%------------------------------------------------------------------------------------------------------------------------------
% Weight:

W_fus = 9.81*m_fus.*[ sind(att_ang) , zeros(cond_numb,1) , cosd(att_ang) ];     % Weight of the engine in the axes [N]
W_pl_out = 9.81*m_pl_R.*[ sind(att_ang) , zeros(cond_numb,1) , cosd(att_ang) ];  % Payload outside of the fuselage weight [N]

%------------------------------------------------------------------------------------------------------------------------------
% Positioning correction in relation to the nose of the fuselage:

r_nose_Ofus = [ x_nose_Ofus , r_CGfus_Ofus(2) , r_CGfus_Ofus(3) ];

r_CGt_nose = r_CGt_Ofus - r_nose_Ofus;
r_CGfus_nose = r_CGfus_Ofus - r_nose_Ofus;

r_Osurf_nose = r_Osurf_Ofus - r_nose_Ofus;
r_Oeng_nose = r_Oeng_Ofus - r_nose_Ofus;
r_Otdpa_nose = r_Otdpa_Ofus - r_nose_Ofus;
r_Ltdpp_r_nose = r_Ltdpp_r_Ofus - r_nose_Ofus;
r_Ltdpp_l_nose = r_Ltdpp_l_Ofus - r_nose_Ofus;

x_nodes = linspace( 0 , L_fus , N_nodes );
dx = abs(x_nodes(2) - x_nodes(1));

% Position index in relation to the length array:
ind_surf = find( ( abs(r_Osurf_nose(1) - x_nodes) - min(abs(r_Osurf_nose(1) - x_nodes)) ) < 1e-8 );
ind_eng = find( ( abs(r_Oeng_nose(1) - x_nodes) - min(abs(r_Oeng_nose(1) - x_nodes)) ) < 1e-8 );
ind_tdpa = find( ( abs(r_Otdpa_nose(1) - x_nodes) - min(abs(r_Otdpa_nose(1) - x_nodes)) ) < 1e-8 );
ind_tdpp = find( ( abs(r_Ltdpp_r_nose(1) - x_nodes) - min(abs(r_Ltdpp_r_nose(1) - x_nodes)) ) < 1e-8 );

%------------------------------------------------------------------------------------------------------------------------------
% Mass and inertia distribution:

e_x_CGfus_L = r_CGfus_nose(1) - L_fus/2;             % CG's eccentricity from half the fuselage length

q_x_med_fus = m_fus/L_fus;                              % Mean mass distribution value along the fuselage length [kg/m]
q_xi_fus = q_x_med_fus*(1 - (6*e_x_CGfus_L)/L_fus);     % First mass distribution value along the fuselage length [kg/m]
q_xf_fus = q_x_med_fus*(1 + (6*e_x_CGfus_L)/L_fus);     % Last mass distribution value along the fuselage length [kg/m]
q_x_fus = linspace( q_xi_fus , q_xf_fus , N_nodes);     % Trapezoidal mass distribution along the fuselage length [kg/m]
m_fus_dist = cumtrapz(x_nodes, q_x_fus);                % Mass along the fuselage length [kg]
% m_fus_test = trapz(x_nodes, q_x_fus) ;
w_x_fus = 9.81.*q_x_fus;                                % Trapezoidal weight distribution along the fuselage length [N/m]
W_fus_dist = cumtrapz(x_nodes, w_x_fus);                % Weight along the fuselage length [N]

i_x_med_fus =  Im_fus./L_fus;
i_xi_fus = i_x_med_fus*(1 - (6*e_x_CGfus_L)/L_fus);
i_xf_fus = i_x_med_fus*(1 + (6*e_x_CGfus_L)/L_fus);
i_x_fus = zeros(3,3,N_nodes);
for i = 1:3
    for j = 1:3
        i_x_fus(i,j,:) = linspace( i_xi_fus(i,j) , i_xf_fus(i,j) , N_nodes );
    end
end
% Im_fus_test = trapz(x_nodes, i_x_fus, 3);
Im_fus_dist = cumtrapz(x_nodes, i_x_fus, 3);


%------------------------------------------------------------------------------------------------------------------------------
% Internal loading distribution:

F_int_dist = zeros(cond_numb, 3, N_nodes);
M_int_dist = zeros(cond_numb, 3, N_nodes);

for k = 2:N_nodes
    x_sec = x_nodes(k);
    r_sec = [ x_sec , r_CGfus_nose(2) , r_CGfus_nose(3) ];

    % Weight of the segment [0 -> x_sec]:
    W_fus_sec = W_fus_dist(k).*[ sind(att_ang) , zeros(cond_numb,1) , cosd(att_ang) ];

    % CG position of the segment [0 -> x_sec]:
    x_CGsec_nose = trapz( x_nodes(1:k) , x_nodes(1:k).*w_x_fus(1:k) ) / trapz( x_nodes(1:k) , w_x_fus(1:k) );
    r_CGsec_nose = [ x_CGsec_nose , r_CGfus_nose(2) , r_CGfus_nose(3) ];
    r_CGsec_CGt = r_CGsec_nose - r_CGt_nose;
    r_CGsec_sec = r_CGsec_nose - r_sec;

    % Segment CG kinematics:
    a_tan = zeros(cond_numb,3);
    a_rad = zeros(cond_numb,3);
    for i = 1:cond_numb
        a_tan(i,:) = cross( alpha(i,:) , r_CGsec_CGt );
        a_rad(i,:) = cross( omega(i,:) , cross( omega(i,:) , r_CGsec_CGt ) );
    end
    a_CGsec = a_CGt + a_tan + a_rad;

    % Accumulate external component loads applied ON or BEFORE section k:
    F_ext_accum = zeros(cond_numb, 3);
    M_ext_accum = zeros(cond_numb, 3);

    for i = 1:cond_numb

        % Surface
        if ind_surf <= k
            F_ext_accum(i,:) = F_ext_accum(i,:) + F_trans_surf(i,:);
            M_ext_accum(i,:) = M_ext_accum(i,:) + M_trans_surf(i,:) + cross( r_Osurf_nose - r_sec , F_trans_surf(i,:) );
        end

        % Engine
        if ind_eng <= k
            F_ext_accum(i,:) = F_ext_accum(i,:) + F_trans_eng(i,:);
            M_ext_accum(i,:) = M_ext_accum(i,:) + M_trans_eng(i,:) + cross( r_Oeng_nose - r_sec , F_trans_eng(i,:) );
        end

        % Auxiliary Landing Gear
        if ind_tdpa <= k
            F_ext_accum(i,:) = F_ext_accum(i,:) + F_trans_tdpa(i,:);
            M_ext_accum(i,:) = M_ext_accum(i,:) + M_trans_tdpa(i,:) + cross( r_Otdpa_nose - r_sec , F_trans_tdpa(i,:) );
        end

        % Main Landing Gear
        if ind_tdpp <= k
            F_tdpp_tot = F_tdpp_r(i,:) + F_tdpp_l(i,:);
            F_ext_accum(i,:) = F_ext_accum(i,:) + F_tdpp_tot;
            M_ext_accum(i,:) = M_ext_accum(i,:) + cross( r_Ltdpp_r_nose - r_sec , F_tdpp_r(i,:) ) + cross( r_Ltdpp_l_nose - r_sec , F_tdpp_l(i,:) );
        end
        
    end

    % Internal reaction calculation at section k:
    for i = 1:cond_numb
        % Inertial Force of segment:
        F_inercial_k = m_fus_dist(k) * a_CGsec(i,:) - W_fus_sec(i,:);

        % Rotational Inertia of segment:
        I_alpha_sec = ( Im_fus_dist(:,:,k) * alpha(i,:)' )';
        gyro_sec = cross( omega(i,:) , ( Im_fus_dist(:,:,k) * omega(i,:)' )' );

        % Moment of inertial forces about cut section r_sec:
        M_inercial_k = I_alpha_sec + gyro_sec + cross( r_CGsec_sec , m_fus_dist(k)*a_CGsec(i,:) ) - cross( r_CGsec_sec , W_fus_sec(i,:) );

        % Total internal load at cut section k (Equilibrium of segment):
        F_int_dist(i, :, k) = F_inercial_k - F_ext_accum(i,:);
        M_int_dist(i, :, k) = M_inercial_k - M_ext_accum(i,:);
    end
end

fprintf("Forces and moments on the nodes (must be ~0)! \n\n")
for i = 1:cond_numb
    fprintf("Condition %i: \n", i)
    fprintf(" - Forces [N]: \n")
    fprintf("   x_i: %8.5f %8.5f %8.5f \n", F_int_dist(i,:,1))
    fprintf("   x_f: %8.5f %8.5f %8.5f \n", F_int_dist(i,:,N_nodes))
    fprintf(" - Moments [Nm]: \n")
    fprintf("   x_i: %8.5f %8.5f %8.5f \n", M_int_dist(i,:,1))
    fprintf("   x_f: %8.5f %8.5f %8.5f \n\n", M_int_dist(i,:,N_nodes))
end


%% Print





%% Save

W_fus_cent = W_fus - 2*W_pl_out;

trans_loads = table( W_fus_cent , W_pl_out , F_trans_surf , M_trans_surf , F_trans_eng , M_trans_eng , ...
    F_trans_tdpa , M_trans_tdpa , F_tdpp_r , F_tdpp_l );

if save_case == 1
    save(save_fus_filename, 'cond_numb', 'N_nodes', 'r_nose_Ofus', 'x_nodes', 'F_int_dist', 'M_int_dist') 
    writetable(trans_loads , 'trans_loads.xlsx')
end