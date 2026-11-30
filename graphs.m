%% Graphs

% Authors: 
%{
    Original: Bernardo Ribeiro Mendes - bemendes2003@gmail.com, september 2026.
%}

% Script description:
%{
    This script plots the graphs from de data generated of the other
    scripts.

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

data_filename = "data_all_fus.mat";

%------------------------------------------------------------------------------------------------------------------------------
% Files names for export:


%% Inputs of data

div_cond = [ 7 , 10 , 17 , 18];

colors = ["#B22222";    % Pastel red
        "#305CDE";      % Pastel blue
        "#AEBB39";      % Pastel green
        "#9D4EDD";      % Pastel purple
        "#F28930";      % Pastel orange
        "#00CBCC";      % Pastel cyan
        "#E93B89"];     % Pastel magenta


%% Data loading

load(data_filename, 'cond_numb', 'N_nodes', 'x_nodes', 'X_grid', 'Y_grid', 'Z_grid', 'fuselage')


%% Attribution

legend_names = repelem("C - ", cond_numb) + [1:cond_numb];


%% Plot

%------------------------------------------------------------------------------------------------------------------------------
% General configurations:

fig_width = 1280;
fig_height = 720;
switch true
    case save_case ~= 1
        set(0, 'defaultTextFontName', 'times new roman', ...
            'defaultAxesFontName', 'times new roman', ...
            'defaultAxesFontSize', 12, ...
            'DefaultFigureWindowStyle', 'docked')
    case save_case == 1
        set(0, 'defaultTextFontName', 'times new roman', ...
            'defaultAxesFontName', 'times new roman', ...
            'defaultAxesFontSize', 12, ...
            'DefaultFigurePosition', [0, 0, fig_width, fig_height], ...
            'DefaultFigureWindowStyle', 'normal')
end


%------------------------------------------------------------------------------------------------------------------------------
% Testing:






%------------------------------------------------------------------------------------------------------------------------------
% Distributed loads - Ground operation conditions:

% Plane xx:
figure('Name', 'Distribuição de Esforços - Operação em solo (xx)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = 1:div_cond(1)
            plot(x_nodes, fuselage(i).F_int_dist(:,1), 'Color', colors(i), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Normal [N]')
        grid on; box on
    nexttile
        hold on
        for i = 1:div_cond(1)
            plot(x_nodes, fuselage(i).M_int_dist(:,1), 'Color', colors(i), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Torçor [Nm]')
        grid on; box on
    lgd = legend(legend_names(1:div_cond(1)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

% Plane yz:
figure('Name', 'Distribuição de Esforços - Operação em solo (yz)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = 1:div_cond(1)
            plot(x_nodes, fuselage(i).F_int_dist(:,2), 'Color', colors(i), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Cisalhante (y) [N]')
        grid on; box on
    nexttile
        hold on
        for i = 1:div_cond(1)
            plot(x_nodes, fuselage(i).M_int_dist(:,3), 'Color', colors(i), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Fletor (z) [Nm]')
        grid on; box on
    lgd = legend(legend_names(1:div_cond(1)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

% Plane zy:
figure('Name', 'Distribuição de Esforços - Operação em solo (zy)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = 1:div_cond(1)
            plot(x_nodes, fuselage(i).F_int_dist(:,3), 'Color', colors(i), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Cisalhante (z) [N]')
        grid on; box on
    nexttile
        hold on
        for i = 1:div_cond(1)
            plot(x_nodes, fuselage(i).M_int_dist(:,2), 'Color', colors(i), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Fletor (y) [Nm]')
        grid on; box on
    lgd = legend(legend_names(1:div_cond(1)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

%------------------------------------------------------------------------------------------------------------------------------
% Distributed Stress - Ground operation conditions:

%{
    figure('Name', 'Distribuição de Tensão Normal - Operação em solo', 'NumberTitle', 'off')
        surf(X_grid, Y_grid, Z_grid, fuselage(3).stress_normal.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
        colormap(jet(256))
        cb = colorbar;
        cb.Label.String = 'Tensão Normal [MPa]';
        xlabel('Comprimento (m)', 'FontSize', 12);
        ylabel('Envergadura (m)', 'FontSize', 12);
        zlabel('Altura (m)', 'FontSize', 12);
        title('Tensão Normal - C_3')
        axis equal;
        switch true
            case save_case == 1
                exportgraphics(gcf, 'Distribuição de Tensão Normal - Operação em solo.png', 'Resolution', 300)
        end
    
    figure('Name', 'Distribuição de Tensão Cisalhante - Operação em solo', 'NumberTitle', 'off')
        surf(X_grid, Y_grid, Z_grid, fuselage(4).stress_shear.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
        colormap(jet(256))
        cb = colorbar;
        cb.Label.String = 'Tensão Cisalhante [MPa]';
        xlabel('Comprimento (m)', 'FontSize', 12);
        ylabel('Envergadura (m)', 'FontSize', 12);
        zlabel('Altura (m)', 'FontSize', 12);
        title('Tensão Cisalhante - C_4')
        axis equal;
        switch true
            case save_case == 1
                exportgraphics(gcf, 'Distribuição de Tensão Cisalhante - Operação em solo.png', 'Resolution', 300)
        end
%}

figure('Name', 'Operação em Solo - Distribuição de tensão C1', 'NumberTitle', 'off')
    tiledlayout(1, 2);
        nexttile
            surf(X_grid, Y_grid, Z_grid, fuselage(1).stress_normal.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
            colormap(jet(256))
            cb = colorbar;
            cb.Label.String = 'Tensão Normal [MPa]';
            xlabel('Comprimento (m)', 'FontSize', 12);
            ylabel('Envergadura (m)', 'FontSize', 12);
            zlabel('Altura (m)', 'FontSize', 12);
            axis equal;
        nexttile
            surf(X_grid, Y_grid, Z_grid, fuselage(1).stress_shear.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
            colormap(jet(256))
            cb = colorbar;
            cb.Label.String = 'Tensão Cisalhante [MPa]';
            xlabel('Comprimento (m)', 'FontSize', 12);
            ylabel('Envergadura (m)', 'FontSize', 12);
            zlabel('Altura (m)', 'FontSize', 12);
            axis equal;
switch true
    case save_case == 1
        set(gcf, 'Position', [0, 0, fig_width, fig_height/2])
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end


figure('Name', 'Operação em Solo - Distribuição de tensão C3', 'NumberTitle', 'off')
    tiledlayout(1, 2);
        nexttile
            surf(X_grid, Y_grid, Z_grid, fuselage(3).stress_normal.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
            colormap(jet(256))
            cb = colorbar;
            cb.Label.String = 'Tensão Normal [MPa]';
            xlabel('Comprimento (m)', 'FontSize', 12);
            ylabel('Envergadura (m)', 'FontSize', 12);
            zlabel('Altura (m)', 'FontSize', 12);
            axis equal;
        nexttile
            surf(X_grid, Y_grid, Z_grid, fuselage(3).stress_shear.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
            colormap(jet(256))
            cb = colorbar;
            cb.Label.String = 'Tensão Cisalhante [MPa]';
            xlabel('Comprimento (m)', 'FontSize', 12);
            ylabel('Envergadura (m)', 'FontSize', 12);
            zlabel('Altura (m)', 'FontSize', 12);
            axis equal;
switch true
    case save_case == 1
        set(gcf, 'Position', [0, 0, fig_width, fig_height/2])
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end


%------------------------------------------------------------------------------------------------------------------------------
% Distributed loads - Flight envelop conditions:

% Plane xx:
figure('Name', 'Distribuição de Esforços - Envelope (xx)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = (div_cond(1) + 1):div_cond(2)
            plot(x_nodes, fuselage(i).F_int_dist(:,1), 'Color', colors(i - div_cond(1)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Normal [N]')
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(1) + 1):div_cond(2)
            plot(x_nodes, fuselage(i).M_int_dist(:,1), 'Color', colors(i - div_cond(1)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Torçor [Nm]')
        grid on; box on
    lgd = legend(legend_names((div_cond(1) + 1):div_cond(2)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

% Plane yz:
figure('Name', 'Distribuição de Esforços - Envelope (yz)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
    hold on
        for i = (div_cond(1) + 1):div_cond(2)
            plot(x_nodes, fuselage(i).F_int_dist(:,2), 'Color', colors(i - div_cond(1)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Cisalhante (y) [N]')
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(1) + 1):div_cond(2)
            plot(x_nodes, fuselage(i).M_int_dist(:,3), 'Color', colors(i - div_cond(1)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Fletor (z) [Nm]')
        grid on; box on
    lgd = legend(legend_names((div_cond(1) + 1):div_cond(2)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

% Plane zy:
figure('Name', 'Distribuição de Esforços - Envelope (zy)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = (div_cond(1) + 1):div_cond(2)
            plot(x_nodes, fuselage(i).F_int_dist(:,3), 'Color', colors(i - div_cond(1)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Cisalhante (z) [N]')
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(1) + 1):div_cond(2)
            plot(x_nodes, fuselage(i).M_int_dist(:,2), 'Color', colors(i - div_cond(1)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Fletor (y) [Nm]')
        grid on; box on
    lgd = legend(legend_names((div_cond(1) + 1):div_cond(2)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

%------------------------------------------------------------------------------------------------------------------------------
% Distributed Stress - Flight envelop conditions:

figure('Name', 'Envelope - Distribuição de tensão C8', 'NumberTitle', 'off')
    tiledlayout(1, 2);
    nexttile
        surf(X_grid, Y_grid, Z_grid, fuselage(8).stress_normal.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
        colormap(jet(256))
        cb = colorbar;
        cb.Label.String = 'Tensão Normal [MPa]';
        xlabel('Comprimento (m)', 'FontSize', 12);
        ylabel('Envergadura (m)', 'FontSize', 12);
        zlabel('Altura (m)', 'FontSize', 12);
        axis equal;
    nexttile
        surf(X_grid, Y_grid, Z_grid, fuselage(8).stress_shear.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
        colormap(jet(256))
        cb = colorbar;
        cb.Label.String = 'Tensão Cisalhante [MPa]';
        xlabel('Comprimento (m)', 'FontSize', 12);
        ylabel('Envergadura (m)', 'FontSize', 12);
        zlabel('Altura (m)', 'FontSize', 12);
        axis equal;
switch true
    case save_case == 1
        set(gcf, 'Position', [0, 0, fig_width, fig_height/2])
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

%------------------------------------------------------------------------------------------------------------------------------
% Distributed loads - Maneuver conditions:

% Plane xx:
figure('Name', 'Distribuição de Esforços - Manobras (xx)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = (div_cond(2) + 1):div_cond(3)
            plot(x_nodes, fuselage(i).F_int_dist(:,1), 'Color', colors(i - div_cond(2)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Normal [N]')
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(2) + 1):div_cond(3)
            plot(x_nodes, fuselage(i).M_int_dist(:,1), 'Color', colors(i - div_cond(2)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Torçor [Nm]')
        grid on; box on
        lgd = legend(legend_names((div_cond(2) + 1):div_cond(3)));
        lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

% Plane yz:
figure('Name', 'Distribuição de Esforços - Manobras (yz)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = (div_cond(2) + 1):div_cond(3)
            plot(x_nodes, fuselage(i).F_int_dist(:,2), 'Color', colors(i - div_cond(2)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Cisalhante (y) [N]')
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(2) + 1):div_cond(3)
            plot(x_nodes, fuselage(i).M_int_dist(:,3), 'Color', colors(i - div_cond(2)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Fletor (z) [Nm]')
        grid on; box on
    lgd = legend(legend_names((div_cond(2) + 1):div_cond(3)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

% Plane zy:
figure('Name', 'Distribuição de Esforços - Manobras (zy)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = (div_cond(2) + 1):div_cond(3)
            plot(x_nodes, fuselage(i).F_int_dist(:,3), 'Color', colors(i - div_cond(2)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Cisalhante (z) [N]')
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(2) + 1):div_cond(3)
            plot(x_nodes, fuselage(i).M_int_dist(:,2), 'Color', colors(i - div_cond(2)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Fletor (y) [Nm]')
        grid on; box on
    lgd = legend(legend_names((div_cond(2) + 1):div_cond(3)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

%------------------------------------------------------------------------------------------------------------------------------
% Distributed Stress - Maneuver conditions:

figure('Name', 'Envelope - Distribuição de tensão C13', 'NumberTitle', 'off')
    tiledlayout(1, 2);
    nexttile
        surf(X_grid, Y_grid, Z_grid, fuselage(13).stress_normal.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
        colormap(jet(256))
        cb = colorbar;
        cb.Label.String = 'Tensão Normal [MPa]';
        xlabel('Comprimento (m)', 'FontSize', 12);
        ylabel('Envergadura (m)', 'FontSize', 12);
        zlabel('Altura (m)', 'FontSize', 12);
        axis equal;
    nexttile
        surf(X_grid, Y_grid, Z_grid, fuselage(13).stress_shear.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
        colormap(jet(256))
        cb = colorbar;
        cb.Label.String = 'Tensão Cisalhante [MPa]';
        xlabel('Comprimento (m)', 'FontSize', 12);
        ylabel('Envergadura (m)', 'FontSize', 12);
        zlabel('Altura (m)', 'FontSize', 12);
        axis equal;
switch true
    case save_case == 1
        set(gcf, 'Position', [0, 0, fig_width, fig_height/2])
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end


%------------------------------------------------------------------------------------------------------------------------------
% Distributed loads - Engine conditions:

% Plane xx:
figure('Name', 'Distribuição de Esforços - Motor (xx)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = (div_cond(3) + 1):div_cond(4)
            plot(x_nodes, fuselage(i).F_int_dist(:,1), 'Color', colors(i - div_cond(3)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Normal [N]')
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(3) + 1):div_cond(4)
            plot(x_nodes, fuselage(i).M_int_dist(:,1), 'Color', colors(i - div_cond(3)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Torçor [Nm]')
        grid on; box on
        lgd = legend(legend_names((div_cond(3) + 1):div_cond(4)));
        lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

% Plane yz:
figure('Name', 'Distribuição de Esforços - Motor (yz)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = (div_cond(3) + 1):div_cond(4)
            plot(x_nodes, fuselage(i).F_int_dist(:,2), 'Color', colors(i - div_cond(3)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Cisalhante (y) [N]')
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(3) + 1):div_cond(4)
            plot(x_nodes, fuselage(i).M_int_dist(:,3), 'Color', colors(i - div_cond(3)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Fletor (z) [Nm]')
        grid on; box on
    lgd = legend(legend_names((div_cond(3) + 1):div_cond(4)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

% Plane zy:
figure('Name', 'Distribuição de Esforços - Motor (zy)', 'NumberTitle', 'off')
    tiledlayout(2, 1);
    nexttile
        hold on
        for i = (div_cond(3) + 1):div_cond(4)
            plot(x_nodes, fuselage(i).F_int_dist(:,3), 'Color', colors(i - div_cond(3)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Força Cisalhante (z) [N]')
        yticks(-50:25:50)
        grid on; box on
    nexttile
        hold on
        for i = (div_cond(3) + 1):div_cond(4)
            plot(x_nodes, fuselage(i).M_int_dist(:,2), 'Color', colors(i - div_cond(3)), 'LineWidth', 2)
        end
        hold off
        xlabel('Comprimento da fuselagem [m]')
        ylabel('Momento Fletor (y) [Nm]')
        grid on; box on
    lgd = legend(legend_names((div_cond(3) + 1):div_cond(4)));
    lgd.Layout.Tile = 'east'; 
switch true
    case save_case == 1
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end

%------------------------------------------------------------------------------------------------------------------------------
% Distributed Stress - Engine conditions:

figure('Name', 'Motor - Distribuição de tensão C18', 'NumberTitle', 'off')
    tiledlayout(1, 2);
    nexttile
        surf(X_grid, Y_grid, Z_grid, fuselage(18).stress_normal.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
        colormap(jet(256))
        cb = colorbar;
        cb.Label.String = 'Tensão Normal [MPa]';
        xlabel('Comprimento (m)', 'FontSize', 12);
        ylabel('Envergadura (m)', 'FontSize', 12);
        zlabel('Altura (m)', 'FontSize', 12);
        axis equal;
    nexttile
        surf(X_grid, Y_grid, Z_grid, fuselage(18).stress_shear.tot/1e6, 'EdgeColor', 'k', 'FaceAlpha', 0.9)
        colormap(jet(256))
        cb = colorbar;
        cb.Label.String = 'Tensão Cisalhante [MPa]';
        xlabel('Comprimento (m)', 'FontSize', 12);
        ylabel('Envergadura (m)', 'FontSize', 12);
        zlabel('Altura (m)', 'FontSize', 12);
        axis equal;
switch true
    case save_case == 1
        set(gcf, 'Position', [0, 0, fig_width, fig_height/2])
        exportgraphics(gcf, strcat(get(gcf, 'name'),'.png') , 'Resolution', 300)
end


%% Save

