%% 04 · 精简版：PID 控制 —— 让质量块走到指定位置
%  用法：只改下面"参数区"，然后运行。
%  对象： m*x'' + c*x' + k*x = F          （质量-弹簧-阻尼，RLC 的孪生方程）
%  控制： F = Kp*e + Ki*∫e dt - Kd*v ,   e = r - x
%  状态： y(:,1)=位置 x   y(:,2)=速度 v   y(:,3)=误差积分 ∫e dt
%
%  口诀： Kp 管"推得多猛"、Kd 管"别冲过头"、Ki 管"最后停准"。
clear; clc; close all;

% ==================== 参数区（改这里） ====================
% --- 被控对象 ---
m = 1;          % 质量 (kg)
c = 2;          % 阻尼系数 (N·s/m)   ← 对象自带的摩擦
k = 10;         % 弹簧刚度 (N/m)     ← 它是"纯 P 有稳态误差"的元凶

% --- 任务 ---
r = 0.1;        % 目标位置 (m)
t_end = 5;      % 仿真时长 (s)

% --- 控制器增益（一次只改一个，看曲线怎么变）---
Kp = 100;       % 比例：↑ 响应更快、稳态误差更小；太大会振荡
Ki = 200;       % 积分：↑ 消除稳态误差更快；太大会超调、积分饱和
Kd = 10;        % 微分：↑ 抑制超调（等于加阻尼）；太大会放大噪声

% --- 想只试某一部分，把不要的置 0 即可 ---
%   只有 P      :  Kp=100, Ki=0,   Kd=0     ← 振荡 + 稳态误差约 9%
%   P + D       :  Kp=100, Ki=0,   Kd=10    ← 不振荡了，误差还在
%   P + I + D   :  Kp=100, Ki=200, Kd=10    ← 默认，误差消掉
% ==========================================================

opts = odeset('RelTol', 1e-8, 'AbsTol', 1e-10);
rhs  = @(t,y) [ y(2) ; ...
                ( Kp*(r-y(1)) + Ki*y(3) - Kd*y(2) - k*y(1) - c*y(2) ) / m ; ...
                ( r - y(1) ) ];
[t, y] = ode45(rhs, [0 t_end], [0; 0; 0], opts);

x = y(:,1);
F = Kp*(r-x) + Ki*y(:,3) - Kd*y(:,2);

% ---------- 性能指标 ----------
xf   = x(end);
zeta = (c+Kd) / (2*sqrt(m*(k+Kp)));              % 等效阻尼比（PD 的功劳）
overshoot = max(0, (max(x)-xf)/abs(xf)*100);     % 相对最终值
ess  = r - xf;                                   % 相对目标值
x_ss = Kp*r/(k+Kp);                              % 纯 P 时会停在哪（理论值）

fprintf('Kp=%.3g  Ki=%.3g  Kd=%.3g\n', Kp, Ki, Kd);
fprintf('  等效阻尼比 ζ     = %.3f   (>0.7 基本不振荡)\n', zeta);
fprintf('  末位置           = %.5f m  (目标 %.5f, 稳态误差 %.5f)\n', xf, r, ess);
fprintf('  超调量           = %.2f%%   峰值控制力 = %.2f N\n', overshoot, max(abs(F)));
if Ki == 0
    fprintf('  提示：Ki=0 时，纯 P 的理论落点 = Kp*r/(k+Kp) = %.5f m\n', x_ss);
end

% ---------- 绘图 ----------
figure('Position', [100 100 900 700], 'Color', 'w');

subplot(2,1,1); hold on; grid on; box on;
plot(t, x, '-', 'LineWidth', 2, 'Color', [0.00 0.45 0.74]);
yline(r, 'k--', 'LineWidth', 1.2);
if Ki == 0
    yline(x_ss, ':', 'LineWidth', 1.2, 'Color', [0.5 0.5 0.5]);
end
xlabel('时间 t (s)'); ylabel('位置 x (m)');
title(sprintf('位置响应   (Kp=%.3g, Ki=%.3g, Kd=%.3g)', Kp, Ki, Kd));
legend({'实际位置', '目标位置'}, 'Location', 'southeast');
set(gca, 'FontName', 'Microsoft YaHei');

subplot(2,1,2); hold on; grid on; box on;
plot(t, F, '-', 'LineWidth', 1.8, 'Color', [0.85 0.33 0.10]);
xlabel('时间 t (s)'); ylabel('控制力 F (N)');
title('控制器输出');
set(gca, 'FontName', 'Microsoft YaHei');

exportgraphics(gcf, 'pid_clean.png', 'Resolution', 150);
fprintf('图片已保存： %s\n', fullfile(pwd, 'pid_clean.png'));
