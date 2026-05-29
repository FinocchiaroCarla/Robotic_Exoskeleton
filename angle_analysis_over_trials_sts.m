%% Joint Angle Analysis - STS
% the present code is to analize joint angles from AS5600 on board during sit-to-stand task 

clc;
clear;
close all;

files = {'1_sts_esp.txt','2_sts_esp.txt','3_sts_esp.txt','4_sts_esp.txt','5_sts_esp.txt'};

all_cycles = [];

for f = 1:length(files)
    
    filename = [files{f}];
    data = readmatrix(filename);

    t      = data(:,1)/1000; %time(s)
    ang    = data(:,2);      %joint angle

    %filtering
    ang = movmean(ang, 5);

    % heel strike detection
    [~, locs_min] = findpeaks(-ang, 'MinPeakDistance', 350);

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
xlabel('% Task Cycle','FontSize', 15);
ylabel('Joint angle (°)','FontSize', 15);
title('Task cycle normalization');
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
xlabel('% Task Cycle','FontSize', 15);
ylabel('Joint angle (°)','FontSize', 15);
title('Mean Task Cycle ± Standard Deviation');
legend([h1(1), h2, h3], {'Cycle', '± STD', 'Mean'}, 'FontSize', 15);
grid on;


