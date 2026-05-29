%% Joint Angle Analysis - WALKING
% the present code is to analize joint angles from AS5600 on board during walking task 

clc;
clear;
close all;

files = {'1_walk_esp.txt','3_walk_esp.txt','5_walk_esp.txt','6_walk_esp.txt','7_walk_esp.txt','9_walk_esp.txt','10_walk_esp.txt'};

all_cycles = [];

for f = 1:length(files)
    
    filename = ['data/' files{f}];
    data = readmatrix(filename);

    t      = data(:,1)/1000; %time(s)
    ang    = data(:,2);      %joint angle

    %filtering
    ang = movmean(ang, 5);

    % heel strike detection
    [~, locs_min] = findpeaks(-ang, 'MinPeakDistance', 150);

    hs_idx = locs_min;

    % segmentation and normalization
    for i = 2:length(hs_idx)-1
        
        idx1 = hs_idx(i);
        idx2 = hs_idx(i+1);

        cycle = ang(idx1:idx2);

        cycle_norm = interp1(...
            linspace(0,100,length(cycle)), ...
            cycle, ...
            linspace(0,100,100) ...
        );

all_cycles = [all_cycles; cycle_norm];
        
    end
end

%% plot mean and std

x = linspace(0,100,100);
mean_cycle = mean(all_cycles, 1);
std_cycle  = std(all_cycles, 0, 1);


figure; 
hold on;
for i = 1:size(all_cycles,1)
    plot(x, all_cycles(i,:), 'LineWidth', 1);
end
xlabel('% Gait Cycle','FontSize', 15);
ylabel('Joint angle (°)','FontSize', 15);
title('Gait normalization');
grid on;



figure; 
hold on;
h1 = plot(x, all_cycles', 'Color', [0.8 0.8 0.8]);
h2 = fill([x fliplr(x)], ...
     [mean_cycle+std_cycle fliplr(mean_cycle-std_cycle)], ...
     [0.2 0.6 1], ...
     'FaceAlpha', 0.3, ...
     'EdgeColor', 'none');
h3 = plot(x, mean_cycle, 'b', 'LineWidth', 2);
xlabel('% Gait Cycle','FontSize', 15);
ylabel('Joint angle (°)','FontSize', 15);
title('Mean Gait Cycle ± Standard Deviation');
legend([h1(1), h2, h3], {'Cycle', '± STD', 'Mean'}, 'FontSize', 15);
grid on;


%% gait phase analysis

x = linspace(0,100,100);

figure;
hold on;

ymin = min(mean_cycle)-5;
ymax = max(mean_cycle)+5;

c1 = [0.2 0.6 1];
c2 = [0 0.7 0];
c3 = [0.8 0.6 0];
c4 = [0.9 0.3 0.3];
c5 = [0.5 0 0.8];

patch([0 10 10 0],     [ymin ymin ymax ymax], c1,...
    'FaceAlpha',0.15,'EdgeColor','none');

patch([10 30 30 10],   [ymin ymin ymax ymax], c2,...
    'FaceAlpha',0.15,'EdgeColor','none');

patch([30 50 50 30],   [ymin ymin ymax ymax], c3,...
    'FaceAlpha',0.15,'EdgeColor','none');

patch([50 80 80 50],   [ymin ymin ymax ymax], c4,...
    'FaceAlpha',0.15,'EdgeColor','none');

patch([80 100 100 80], [ymin ymin ymax ymax], c5,...
    'FaceAlpha',0.15,'EdgeColor','none');

plot(x, mean_cycle, 'k', 'LineWidth', 2);

xlabel('% Gait Cycle','FontSize',15);
ylabel('Joint Angle (°)','FontSize',15);
title('Knee Angle');
grid on;

xlim([0 100]);
ylim([ymin ymax]);

