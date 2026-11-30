%% Load distribution along the fuselage

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    This script calculates the distributed stress along the fuselage length
    of a aerodesign aircraft based on the distributed loads.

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
cond_plot = 3;

%------------------------------------------------------------------------------------------------------------------------------
% Files names for import:

data_loads_ext_filename = "data_loads_ext.mat";
data_loading_filename = "dist_loads_fuselage.mat";

%------------------------------------------------------------------------------------------------------------------------------
% Files names for export:

save_all_fus = "data_all_fus.mat";


%% Inputs of data

h_sec = 0.125;           % Height of the fuselage's section [m]
w_sec = 0.121;           % Width of the fuselage's section [m]

wall_thic = 0.003;

r_Naxis_Ofus = [ -0.0690  , 0 , -0.0535 ];

%------------------------------------------------------------------------------------------------------------------------------
% Resolution:

n_pts_wall = 15;        % Number of elements per section


%% Data loading

load(data_loads_ext_filename, 'cond_desc')
load(data_loading_filename, 'cond_numb', 'N_nodes', 'r_nose_Ofus', 'x_nodes', 'F_int_dist', 'M_int_dist')


%% Attribution

r_L_Naxis = r_nose_Ofus - r_Naxis_Ofus;

%------------------------------------------------------------------------------------------------------------------------------
% Discretization of the section perimeter:

y_top = linspace(-w_sec/2, w_sec/2, n_pts_wall);
y_bot = linspace(w_sec/2, -w_sec/2, n_pts_wall);
y_rgt = repmat(w_sec/2, 1, n_pts_wall);           
y_lft = repmat(-w_sec/2, 1, n_pts_wall); 

z_top = repmat(-h_sec/2, 1, n_pts_wall);
z_bot = repmat(h_sec/2, 1, n_pts_wall);
z_rgt = linspace(-h_sec/2, h_sec/2, n_pts_wall);
z_lft = linspace(h_sec/2, -h_sec/2, n_pts_wall);

y_perim = [y_top, y_rgt, y_bot, y_lft];
z_perim = [z_top, z_rgt, z_bot, z_lft];
N_perim = length(y_perim);

X_grid = repmat(x_nodes(:), 1, N_perim);
Y_grid = repmat(y_perim, N_nodes, 1);
Z_grid = repmat(z_perim, N_nodes, 1);


%% Calculations

%------------------------------------------------------------------------------------------------------------------------------
% Geometric properties of the section:

a = h_sec*w_sec;
Ia_y = (1/12)*( w_sec*h_sec^3 - (w_sec - 2*wall_thic)*(h_sec - 2*wall_thic)^3);
Ia_z = (1/12)*( h_sec*w_sec^3 - (h_sec - 2*wall_thic)*(w_sec - 2*wall_thic)^3);

a_m = a - (h_sec - wall_thic)*(w_sec - wall_thic);

% Shear flow variation on y axis:
Qy_top = y_top .* wall_thic .* (h_sec/2);
Qy_rgt = (wall_thic/2) * ((h_sec/2)^2 - z_rgt.^2) + (w_sec * wall_thic * h_sec)/2;
Qy_bot = y_bot .* wall_thic .* (h_sec/2);
Qy_lft = (wall_thic/2) * ((h_sec/2)^2 - z_lft.^2) + (w_sec * wall_thic * h_sec)/2;

% Shear flow variation on z axis:
Qz_top = (wall_thic/2) * ((w_sec/2)^2 - y_top.^2) + (h_sec * wall_thic * w_sec)/2;
Qz_rgt = z_rgt .* wall_thic .* (w_sec/2);
Qz_bot = (wall_thic/2) * ((w_sec/2)^2 - y_bot.^2) + (h_sec * wall_thic * w_sec)/2;
Qz_lft = z_lft .* wall_thic .* (w_sec/2);


Qy_perim = [Qy_top, Qy_rgt, Qy_bot, Qy_lft];
Qz_perim = [Qz_top, Qz_rgt, Qz_bot, Qz_lft];


for i = 1:cond_numb

    %------------------------------------------------------------------------------------------------------------------------------
    % Force indexing and signal conversion:
    
    Nx = squeeze(F_int_dist(i, 1, :));
    My = squeeze(M_int_dist(i, 2, :));
    Mz = squeeze(M_int_dist(i, 3, :));
    Vy = squeeze(F_int_dist(i, 2, :));
    Vz = squeeze(F_int_dist(i, 3, :));
    Mx = squeeze(M_int_dist(i, 1, :));
    
    Nx_grid = repmat(Nx, 1, N_perim);
    My_grid = repmat(My, 1, N_perim);
    Mz_grid = repmat(Mz, 1, N_perim);
    Vy_grid = repmat(Vy, 1, N_perim);
    Vz_grid = repmat(Vz, 1, N_perim);
    Mx_grid = repmat(Mx, 1, N_perim);
    
    %------------------------------------------------------------------------------------------------------------------------------
    % Normal stress:
    
    Sigma_Nx = repmat(Nx ./ a, 1, N_perim);
    Sigma_My = (My * z_perim) ./ Ia_y; 
    Sigma_Mz = -(Mz * y_perim) ./ Ia_z;
    
    Sigma_total = Sigma_Nx + Sigma_My + Sigma_Mz;
    
    %------------------------------------------------------------------------------------------------------------------------------
    % Shear stress:
    
    Tau_Mx = repmat( Mx ./ (2 * wall_thic * a_m) , 1, N_perim);
    Tau_Vy = (Vy * Qz_perim) ./ (Ia_z * 2 * wall_thic);
    Tau_Vz = (Vz * Qy_perim) ./ (Ia_y * 2 * wall_thic);
    
    Tau_total = Tau_Mx + Tau_Vy + Tau_Vz;
    
    %------------------------------------------------------------------------------------------------------------------------------
    % Struct:
    
    fuselage(i).Name          = cond_desc{i};
    fuselage(i).F_int_dist    = squeeze(F_int_dist(i, :, :))';
    fuselage(i).M_int_dist    = squeeze(M_int_dist(i, :, :))';
    
    fuselage(i).stress_normal.tot       = Sigma_total;
    fuselage(i).stress_normal.axial     = Sigma_Nx;
    fuselage(i).stress_normal.flex_y    = Sigma_My;
    fuselage(i).stress_normal.flex_z    = Sigma_Mz;
    fuselage(i).stress_shear.tot        = Tau_total;
    fuselage(i).stress_shear.torsion    = Tau_Mx;
    fuselage(i).stress_shear.shear_y    = Tau_Vy;
    fuselage(i).stress_shear.shear_z    = Tau_Vz;

end


%% Save

switch save_case
    case 1
        save(save_all_fus, 'cond_numb', 'N_nodes', 'x_nodes', 'X_grid', 'Y_grid', 'Z_grid', 'fuselage')
end


%% Plot

%------------------------------------------------------------------------------------------------------------------------------
% General configurations:

set(0, 'defaultTextFontName', 'times new roman', ...
    'defaultAxesFontName', 'times new roman', ...
    'defaultAxesFontSize', 12)

%------------------------------------------------------------------------------------------------------------------------------
% Test plot:

figure('Name', 'Distribuição de Tensão Normal', 'NumberTitle', 'off')
    surf(X_grid, Y_grid, Z_grid, fuselage(cond_plot).stress_normal.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
    colormap(jet(256))
    cb = colorbar;
    cb.Label.String = 'Tensão Normal [MPa]';
    xlabel('Comprimento (m)', 'FontSize', 12);
    ylabel('Envergadura (m)', 'FontSize', 12);
    zlabel('Altura (m)', 'FontSize', 12);
    title(  strcat( 'C' , num2str(cond_plot) ) )
    axis equal;

figure('Name', 'Distribuição de Tensão Cisalhante', 'NumberTitle', 'off')
    surf(X_grid, Y_grid, Z_grid, fuselage(cond_plot).stress_shear.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
    colormap(jet(256))
    cb = colorbar;
    cb.Label.String = 'Tensão Cisalhante [MPa]';
    xlabel('Comprimento (m)', 'FontSize', 12);
    ylabel('Envergadura (m)', 'FontSize', 12);
    zlabel('Altura (m)', 'FontSize', 12);
    title( strcat( 'C' , num2str(cond_plot) ) )
    axis equal;


