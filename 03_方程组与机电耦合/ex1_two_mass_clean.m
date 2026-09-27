%% 例 1 · 精简版：双质量块弹簧振动
%  用法：改下面"参数区"就行，其他不用动。
%  状态含义： y(:,1)=x1   y(:,2)=v1   y(:,3)=x2   y(:,4)=v2
%  物理模型： 墙—k1—[m1]—k2—[m2]   （向右为正，无阻尼、无外力）
clear; clc; close all;

% ==================== 参数区（改这里） ====================
% ★ 这里的默认值和 ex1_two_mass_teach.m 完全一致，
%   所以两个版本算的是同一道题，结果应该一模一样（方便对照）。
m1    = 1;        % 质量块 1 的质量 (kg)
m2    = 1;        % 质量块 2 的质量 (kg)
k1    = 2;        % 左边弹簧刚度 (N/m)
k2    = 1;        % 右边弹簧刚度 (N/m)
x2_0  = 0.1;      % m2 的初始位移 (m)   ← 想看得更夸张就改成 2
t_end = 20;       % 仿真时长 (s)
% ==========================================================

% 状态向量 y = [x1; v1; x2; v2]
f = @(t,y) [  y(2) ; ...
             (-k1*y(1) + k2*(y(3) - y(1))) / m1 ; ...
              y(4) ; ...
             (-k2*(y(3) - y(1))) / m2 ];

[t, y] = ode45(f, [0 t_end], [0; 0; x2_0 ; 0]);

% 能量守恒检查（无阻尼系统的总机械能应恒定）
E = 0.5*m1*y(:,2).^2 + 0.5*m2*y(:,4).^2 ...
  + 0.5*k1*y(:,1).^2 + 0.5*k2*(y(:,3) - y(:,1)).^2;
fprintf('总能量 %.6f J，全程最大波动 %.2e J\n', E(1), max(abs(E - E(1))));

% 绘图
figure;
subplot(2,1,1);
plot(t, y(:,1), 'b-', t, y(:,3), 'r-', 'LineWidth', 1.5);
grid on; legend('x_1 (m1)', 'x_2 (m2)');
xlabel('时间 t (s)'); ylabel('位移 (m)'); title('位移');
set(gca, 'FontName', 'Microsoft YaHei');

subplot(2,1,2);
plot(t, y(:,2), 'b-', t, y(:,4), 'r-', 'LineWidth', 1.5);
grid on; legend('v_1', 'v_2');
xlabel('时间 t (s)'); ylabel('速度 (m/s)'); title('速度');
set(gca, 'FontName', 'Microsoft YaHei');

exportgraphics(gcf, 'ex1_two_mass_clean.png', 'Resolution', 150);
fprintf('图片已保存： %s\n', fullfile(pwd, 'ex1_two_mass_clean.png'));
