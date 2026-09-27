%% 例 2 · 精简版：直流电机（机电耦合）
%  用法：改下面"参数区"就行。
%  状态含义： y(:,1)=电流 i (A)   y(:,2)=转速 ω (rad/s)
%  方程： L·di/dt = V - R·i - Ke·ω      （电气）
%         J·dω/dt = Kt·i - b·ω         （机械）
clear; clc; close all;

% ==================== 参数区（改这里） ====================
V  = 12;        % 电源电压 (V)
R  = 1;         % 电枢电阻 (Ω)
L  = 0.1;       % 电枢电感 (H)
Ke = 0.1;       % 反电动势常数 (V·s/rad)
Kt = 0.1;       % 转矩常数 (N·m/A)
J  = 0.01;      % 转动惯量 (kg·m²)
b  = 0.005;     % 粘性阻尼系数 (N·m·s/rad)
t_end = 10;     % 仿真时长 (s)
% ==========================================================

f = @(t,y) [ (V - R*y(1) - Ke*y(2)) / L ; ...
             (Kt*y(1) - b*y(2)) / J ];

[t, y] = ode45(f, [0 t_end], [0; 0]);

% 稳态理论值（用于校验）
i_ss     = V*b / (Ke*Kt + R*b);
omega_ss = V*Kt / (Ke*Kt + R*b);
fprintf('稳态： i=%.4f A (仿真 %.4f)   ω=%.4f rad/s (仿真 %.4f)  = %.0f rpm\n', ...
        i_ss, y(end,1), omega_ss, y(end,2), omega_ss*60/(2*pi));
fprintf('启动电流 V/R = %.2f A\n', V/R);

% 绘图
figure;
subplot(2,1,1);
plot(t, y(:,1), 'b-', t, i_ss*ones(size(t)), 'r--', 'LineWidth', 1.5);
grid on; legend('电流 i', '稳态值');
xlabel('时间 t (s)'); ylabel('电流 (A)'); title('电机电流');
set(gca, 'FontName', 'Microsoft YaHei');

subplot(2,1,2);
plot(t, y(:,2), 'm-', t, omega_ss*ones(size(t)), 'r--', 'LineWidth', 1.5);
grid on; legend('转速 \omega', '稳态值');
xlabel('时间 t (s)'); ylabel('角速度 (rad/s)'); title('电机转速');
set(gca, 'FontName', 'Microsoft YaHei');

exportgraphics(gcf, 'ex2_dc_motor_clean.png', 'Resolution', 150);
fprintf('图片已保存： %s\n', fullfile(pwd, 'ex2_dc_motor_clean.png'));
