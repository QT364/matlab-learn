%% 例 3 · 精简版：电机驱动弹簧负载（机电耦合，3 个状态）
%  用法：改下面"参数区"就行。
%  状态含义： y(:,1)=电流 i (A)   y(:,2)=位移 x (m)   y(:,3)=速度 v (m/s)
%  方程： L·di/dt = V - R·i - Ke·(v/r)          （电气）
%         dx/dt   = v                           （定义式）
%         m·dv/dt = Kt·i/r - k·x - c·v          （机械）
%  说明： 忽略了电机转子惯量；若考虑，令 m = m + J/r^2 即可。
clear; clc; close all;

% ==================== 参数区（改这里） ====================
% ★ 这里的默认值和 ex3_motor_spring_teach.m 完全一致，两个版本结果应该一样。
V  = 12;        % 电源电压 (V)
R  = 1;         % 电枢电阻 (Ω)
L  = 0.1;       % 电枢电感 (H)
Ke = 0.1;       % 反电动势常数 (V·s/rad)
Kt = 0.1;       % 转矩常数 (N·m/A)
r  = 0.02;      % 齿轮半径 (m)
m  = 1;         % 负载质量 (kg)
k  = 600;       % 弹簧刚度 (N/m)
c  = 30;        % 阻尼系数 (N·s/m)  ← 改成 2 会看到明显振荡，
                %   但那时 t_end=2 s 内系统还没停下来，
                %   下面那句"稳态对比"就对不上了（要看得把 t_end 加到 10 以上）
t_end = 2;      % 仿真时长 (s)
% ==========================================================

f = @(t,y) [ (V - R*y(1) - Ke*(y(3)/r)) / L ; ...
              y(3) ; ...
             (Kt*y(1)/r - k*y(2) - c*y(3)) / m ];

[t, y] = ode45(f, [0 t_end], [0; 0; 0]);

% 稳态理论值（用于校验）
i_ss = V / R;
x_ss = Kt * i_ss / (r * k);
fprintf('稳态： i=%.4f A (仿真 %.4f)   x=%.4f m (仿真 %.4f)   v=%.4f (仿真 %.4f)\n', ...
        i_ss, y(end,1), x_ss, y(end,2), 0, y(end,3));

% 绘图
figure;
subplot(3,1,1);
plot(t, y(:,1), 'b-', 'LineWidth', 1.5);
grid on; xlabel('时间 t (s)'); ylabel('电流 (A)'); title('① 电枢电流');
set(gca, 'FontName', 'Microsoft YaHei');

subplot(3,1,2);
plot(t, y(:,2), 'r-', 'LineWidth', 1.5);
grid on; xlabel('时间 t (s)'); ylabel('位移 (m)'); title('② 负载位移');
set(gca, 'FontName', 'Microsoft YaHei');

subplot(3,1,3);
plot(t, y(:,3), 'm-', 'LineWidth', 1.5);
grid on; xlabel('时间 t (s)'); ylabel('速度 (m/s)'); title('③ 负载速度');
set(gca, 'FontName', 'Microsoft YaHei');

exportgraphics(gcf, 'ex3_motor_spring_clean.png', 'Resolution', 150);
fprintf('图片已保存： %s\n', fullfile(pwd, 'ex3_motor_spring_clean.png'));
