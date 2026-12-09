clc; clear; close all;
bdclose('all');

model = 'Solar_Tracker_PID';
if exist([model '.slx'], 'file')
    delete([model '.slx']);
end
new_system(model);
open_system(model);
set_param(model, 'Location', [100 100 1050 600]);

add_block('simulink/Sources/Sine Wave', [model '/Sun Angle'], ...
    'Amplitude', '60', 'Bias', '0', 'Frequency', '0.15', 'Position', [40 80 80 120]);
add_block('simulink/Math Operations/Sum', [model '/Error'], ...
    'Inputs', '+-', 'Position', [140 85 170 115]);
add_block('simulink/Continuous/PID Controller', [model '/PID Controller'], ...
    'P', '4', 'I', '0.8', 'D', '0.5', 'Position', [220 80 280 120]);
add_block('simulink/Discontinuities/Saturation', [model '/Servo Limit'], ...
    'UpperLimit', '65', 'LowerLimit', '-65', 'Position', [330 85 370 115]);
add_block('simulink/Continuous/Transfer Fcn', [model '/Solar Panel'], ...
    'Numerator', '[1]', 'Denominator', '[0.8 1]', 'Position', [420 80 490 120]);
add_block('simulink/Signal Routing/Mux', [model '/Mux'], ...
    'Inputs', '2', 'Position', [560 140 565 200]);
add_block('simulink/Sinks/Scope', [model '/Scope'], ...
    'Position', [630 155 670 185]);
add_block('simulink/Sinks/To Workspace', [model '/To Workspace'], ...
    'VariableName', 'tracker_data', 'Position', [630 220 710 250]);

add_line(model, 'Sun Angle/1',      'Error/1');
add_line(model, 'Error/1',          'PID Controller/1');
add_line(model, 'PID Controller/1', 'Servo Limit/1');
add_line(model, 'Servo Limit/1',    'Solar Panel/1');
add_line(model, 'Solar Panel/1',    'Error/2',        'autorouting', 'on');
add_line(model, 'Sun Angle/1',      'Mux/1',          'autorouting', 'on');
add_line(model, 'Solar Panel/1',    'Mux/2',          'autorouting', 'on');
add_line(model, 'Mux/1',            'Scope/1');
add_line(model, 'Mux/1',            'To Workspace/1', 'autorouting', 'on');

set_param(model, 'StopTime', '20', 'Solver', 'ode45');
save_system(model);

out = sim(model);
open_system([model '/Scope']);
open_system(model);

ts = out.get('tracker_data');
figure('Name', 'Solar Tracker PID Response', 'Color', 'w');
plot(ts.Time, ts.Data(:,1), '--r', 'LineWidth', 1.8); hold on;
plot(ts.Time, ts.Data(:,2), '-b', 'LineWidth', 2);
grid on;
xlabel('Time (s)');
ylabel('Angle (deg)');
title('Sun Angle vs. Solar Panel Angle');
legend('Sun Angle', 'Panel Angle (PID)', 'Location', 'northeast');
