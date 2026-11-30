%% Stress distribution on the laminate's ply

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    The coordinate system is oriented as:
        - 'x' axis along the fuselage length of the aircraft (pointing from nose to tail);
        - 'y' axis along wingspan of the main wing (pointing left to right looking to the nose);
        - 'z' axis from upwards to downwards (top to bottom).
%}


%% Clear all

clear;
close all;
clc;


%% Inputs of files and script conditions

save_case = 0;

% Files names for import/export:

data_filename = "data_all_fus.mat";
save_filename = "data_laminate.mat";


%% Input

%--------------------------------------------------------------------------
% Laminate materials properties:

% Carbon:
Mat_carbon.E1   = 135.0e9;      % Elasticity modulus 1 [Pa]
Mat_carbon.E2   =  10.0e9;      % Elasticity modulus 2 [Pa]
Mat_carbon.nu12 =   0.30;       % Poisson coefficient
Mat_carbon.G12  =   5.0e9;      % Shear modulus [Pa]
Mat_carbon.XT   = 1500.0e6;     % Traction strength 1 [Pa]
Mat_carbon.XC   = -1200.0e6;    % Compression strength 1 [Pa]
Mat_carbon.YT   =   50.0e6;     % Traction strength 2 [Pa]
Mat_carbon.YC   =  -200.0e6;    % Compression strength 2 [Pa]
Mat_carbon.S12  =   80.0e6;     % Shear strength [Pa]

% Balsa wood:
Mat_balsa.E1    =   3.5e9;      % Elasticity modulus 1 [Pa]
Mat_balsa.E2    =   0.15e9;     % Elasticity modulus 2 [Pa]
Mat_balsa.nu12  =   0.30;       % Poisson coefficient
Mat_balsa.G12   =   0.12e9;     % Shear modulus [Pa]
Mat_balsa.XT    =   35.0e6;     % Traction strength 1 [Pa]
Mat_balsa.XC    =   -25.0e6;    % Compression strength 1 [Pa]
Mat_balsa.YT    =    3.0e6;     % Traction strength 2 [Pa]
Mat_balsa.YC    =    -8.0e6;    % Compression strength 2 [Pa]
Mat_balsa.S12   =    3.0e6;     % Shear strength [Pa]

%--------------------------------------------------------------------------
% Laminate stacking, orientation and thickness:

plies(1) = struct('mat', Mat_carbon, 'theta',   0, 't', 0.0001875);
plies(2) = struct('mat', Mat_carbon, 'theta',  90, 't', 0.0001875);
plies(3) = struct('mat', Mat_carbon, 'theta',   0, 't', 0.0001875);
plies(4) = struct('mat', Mat_carbon, 'theta',  90, 't', 0.0001875);
plies(5) = struct('mat', Mat_balsa,  'theta',   0, 't', 0.0015);
plies(6) = struct('mat', Mat_carbon, 'theta',  90, 't', 0.0001875);
plies(7) = struct('mat', Mat_carbon, 'theta',   0, 't', 0.0001875);
plies(8) = struct('mat', Mat_carbon, 'theta',  90, 't', 0.0001875);
plies(9) = struct('mat', Mat_carbon, 'theta',   0, 't', 0.0001875);


%% Data Loading

load(data_filename, 'cond_numb', 'N_nodes', 'x_nodes', 'X_grid', 'Y_grid', 'Z_grid', 'fuselage')


%% Attribution

size_grid = size(fuselage(1).stress_normal.tot);
num_plies = length(plies);
h = sum([plies.t]);             % Total thickness of the laminate

Q_mats     = zeros(3, 3, num_plies);
Q_bar_mats = zeros(3, 3, num_plies);
T_mats     = zeros(3, 3, num_plies);
A          = zeros(3, 3);

% Coeficientes de Tsai-Wu pré-calculados para cada lâmina no seu eixo material (1,2):

TW_coeffs  = struct('F1', 0, 'F11', 0, 'F2', 0, 'F22', 0, 'F66', 0, 'F12', 0);
TW_coeffs  = repmat(TW_coeffs, num_plies, 1);

inner_struct = struct('sigma_1', zeros(size_grid), ...
                      'sigma_2', zeros(size_grid), ...
                      'tau', zeros(size_grid), ...
                      'FC', zeros(size_grid));
inner_array  = repmat(inner_struct, num_plies, 1);
outer_struct = struct('ply', inner_array);
stress_ply   = repmat(outer_struct, cond_numb, 1);


%% Calculation of Laminate Matrices and Tsai-Wu Coefficients

fprintf("Properties on each ply: \n\n ")
for w = 1:num_plies
    mat  = plies(w).mat;
    E1   = mat.E1;
    E2   = mat.E2;
    nu12 = mat.nu12;
    nu21 = nu12 * E2 / E1;
    G12  = mat.G12;

    % Stiffness matrix reduced in the principal axes (1, 2):
    denom = 1 - nu12 * nu21;
    Q = [ E1/denom,       nu12*E2/denom, 0;
          nu12*E2/denom,  E2/denom,      0;
          0,              0,             G12 ];

    % Stress transformation matrix [T] (from global x-y to material 1-2):
    th = plies(w).theta;
    c  = cosd(th); s = sind(th);
    T  = [ c^2,   s^2,   2*c*s;
           s^2,   c^2,  -2*c*s;
          -c*s,   c*s,   c^2 - s^2 ];

    % Stiffness matrix in finite element global axes:
    % Q_bar = inv(T) * Q * inv(T)';
    Q_bar = abs(Q*T);
    Q_mats(:,:,w)     = Q;
    T_mats(:,:,w)     = T;
    Q_bar_mats(:,:,w) = Q_bar;

    % Extensional stiffness matrix [A]
    A = A + Q_bar * plies(w).t;

    % Tsai-Wu coefficients:
    TW_coeffs(w).F1  = (1/mat.XT) - (1/mat.XC);
    TW_coeffs(w).F11 = -1 / (mat.XT * mat.XC);
    TW_coeffs(w).F2  = (1/mat.YT) - (1/mat.YC);
    TW_coeffs(w).F22 = -1 / (mat.YT * mat.YC);
    TW_coeffs(w).F66 = 1 / (mat.S12^2);
    TW_coeffs(w).F12 = -0.5 / sqrt(mat.XT * mat.XC * mat.YT * mat.YC);      % Approximation of F12:

    % fprintf("Ply %i: \n\n", w)
    % fprintf("- Stifiness matrix global: \n")
    % disp(Q)
    % fprintf("- Stifiness matrix local: \n")
    % disp(Q_bar)
    % fprintf("\n")
end

a = inv(A);

E1_eq   = A(1,1)/h;
E2_eq   = A(2,2)/h;
G12_eq  = A(3,3)/h;
nu12_eq = -a(1,2) / a(1,1);


%% Calculation of Stresses and Failure Criterion

for i = 1:cond_numb
    for j = 1:size_grid(1)
        for k = 1:size_grid(2)
    
            % Total stress on element (j,k):
            stress_eq = [ fuselage(i).stress_normal.tot(j,k); 0; fuselage(i).stress_shear.tot(j,k) ]; % [3x1]
    
            % Equivalent deformation in laminate:
            N = h * stress_eq;
            % eps0 = a * N;
            eps0 = A\(stress_eq*h);
            
            % Stress and failure index for each ply w:
            for w = 1:num_plies

                % Main axis stress:
                stress_w = T_mats(:,:,w) * (Q_bar_mats(:,:,w) * eps0);
                    
                s1  = stress_w(1);
                s2  = stress_w(2);
                t12 = stress_w(3);

                stress_ply(i).ply(w).sigma_1(j,k) = s1;
                stress_ply(i).ply(w).sigma_2(j,k) = s2;
                stress_ply(i).ply(w).tau(j,k)     = t12;
    
                % Ply coefficients:
                C = TW_coeffs(w);

                % Tsai-Wu failure criteria equation (left side):
                stress_ply(i).ply(w).FC(j,k) = C.F11*(s1^2) + C.F22*(s2^2) + ...
                                              C.F1*s1 + C.F2*s2 + ...
                                              C.F12*s1*s2 + C.F66*(t12^2);
            end
        end
    end
end


%% Print

fprintf("Tsai-Wu FC on critical ply: \n\n")
for i = 1:cond_numb
    fprintf('Condition %i: \n', i)
    max_FC_values = zeros(num_plies, 1);
    for w = 1:num_plies
        max_FC_values(w) = max( stress_ply(i).ply(w).FC(:) );
        fprintf('- Ply %i: FC = %.5f \n', w, max_FC_values(w))
    end
    [max_val, critical_ply] = max(max_FC_values);
    fprintf('- Critical value: FC = %.5f on ply %d \n\n', max_val, critical_ply);
end


%% Save

switch save_case
    case 1
        save(save_filename, 'stress_ply');
end