%% 05 · 教学版：弹簧振子的二维动画
% =========================================================================
% 【这一课讲什么】
%   MATLAB 完全能做动画，不需要任何额外工具箱。核心只有三步：
%       ① 先把画面上的图形对象【一次性建好】，拿到它们的"句柄"
%       ② 在 for 循环里用 set() 改这些对象的数据
%       ③ drawnow 刷新画面
%
%   【关键概念：句柄 handle】
%       h = plot(...)                  ← h 不是图像，是这个对象的"身份证"
%       set(h, 'XData', 新数组)         ← 拿着身份证去改它的数据
%       ★ 动画 = 反复改数据 + 反复刷新
%
%   【新手最常犯的错】
%       在循环里反复 plot()。那样每帧都新建一个对象，越跑越卡，最后图上一堆线。
%       正确做法：循环【外面】建一次，循环【里面】只 set()。
%
%   【动画三件套速记】
%       建一次 → 改多次 → drawnow
% =========================================================================
clear; clc; close all;

%% ==================== 参数区 ====================
% --- 物理参数（和 02 的弹簧振子一样）---
m = 1;          % 质量 (kg)
c = 0.8;        % 阻尼系数 (N·s/m)   ← 改大它，动画会慢慢停下来
k = 20;         % 弹簧刚度 (N/m)     ← 改大它，振得更快
x0 = 0.3;       % 初始位移 (m)
v0 = 0;         % 初始速度 (m/s)
t_end = 5;      % 总时长 (s)
fps = 50;       % 帧率（每秒多少帧，越大越流畅）

% --- 画面尺寸参数（纯为好看，不影响物理）---
x_wall  = -0.6;   % 墙的位置 (m)
blk_w   = 0.2;    % 质量块宽度 (m)
blk_h   = 0.2;    % 质量块高度 (m)
n_coil  = 8;      % 弹簧圈数
coil_am = 0.05;   % 弹簧横向起伏幅度 (m)

gif_step = 2;     % 每隔几帧存一次 GIF（存太密文件会很大）
% ==============================================

%% ==================== 第 1 步：先解方程（和 02 一模一样） ====================
rhs = @(t, y) [ y(2) ; (-k*y(1) - c*y(2)) / m ];
[t, y] = ode45(rhs, [0 t_end], [x0; v0]);
x = y(:,1);

% ★ 动画不需要 ode45 那么多点，重采样到 fps 帧就够了
tq = linspace(0, t_end, round(t_end*fps));
xq = interp1(t, x, tq);
tq = tq(:);                        % 统一成列向量，避免后面 [] 拼接维度不一致
xq = xq(:);
n_frame = numel(tq);

zeta = c / (2*sqrt(m*k));
if zeta < 1
    regime = '欠阻尼（会来回振荡）';
elseif abs(zeta-1) < 1e-6
    regime = '临界阻尼（最快回到原位且不振荡）';
else
    regime = '过阻尼（慢慢爬回去，不振荡）';
end
fprintf('方程解出 %d 个点，重采样成 %d 帧\n', numel(t), n_frame);
fprintf('阻尼比 ζ = %.3f  →  %s\n\n', zeta, regime);

%% ==================== 第 2 步：把"画布"建好 ====================
% ★★ 所有图形对象都在循环【外面】建一次，后面循环里只改不改建 ★★
fig = figure('Position', [100 100 900 620], 'Color', 'w');

% ---------- 上：动画区 ----------
ax1 = subplot(2,1,1); hold(ax1, 'on'); box(ax1, 'on');
axis(ax1, [x_wall-0.25, max([xq;0])+0.40, -0.45, 0.45]);
set(ax1, 'XTick', [], 'YTick', [], 'FontName', 'Microsoft YaHei', 'FontSize', 10);
title(ax1, '弹簧振子动画', 'FontSize', 13, 'FontWeight', 'bold');

% 左边的墙（画一条粗竖线装成墙）
plot(ax1, [x_wall x_wall], [-0.28 0.28], 'k-', 'LineWidth', 6);

% 平衡位置参考线
plot(ax1, [0 0], [-0.28 0.28], 'k:', 'LineWidth', 1);
text(ax1, 0.02, -0.36, '平衡位置 x=0', 'FontSize', 9, 'Color', [0.4 0.4 0.4]);

% 弹簧（先按初始位置画一帧，只为拿到句柄）
[xs, ys] = spring_coil(x_wall, x0 - blk_w/2, 0, n_coil, coil_am);
hSpring = plot(ax1, xs, ys, '-', 'Color', [0.35 0.35 0.35], 'LineWidth', 1.8);

% 质量块（用 patch 画的多边形，方便整块移动）
[bx, by] = block_xy(x0, blk_w, blk_h);
hBlock = patch(ax1, 'XData', bx, 'YData', by, ...
               'FaceColor', [0.20 0.45 0.75], 'EdgeColor', [0.10 0.25 0.45], ...
               'LineWidth', 1.5);

% 顶部的实时数据文字
hText = text(ax1, mean([x_wall, max(xq)]), 0.33, '', ...
             'FontSize', 11, 'HorizontalAlignment', 'center', ...
             'FontWeight', 'bold', 'Color', [0.85 0.33 0.10]);

% ---------- 下：x-t 曲线区 ----------
ax2 = subplot(2,1,2); hold(ax2, 'on'); grid(ax2, 'on'); box(ax2, 'on');
% 完整的位移曲线（浅灰，作为"全程背景"）
hLine = plot(ax2, t, x, '-', 'Color', [0.75 0.75 0.75], 'LineWidth', 1);
% 随时间移动的红点
hDot = plot(ax2, tq(1), xq(1), 'o', 'MarkerSize', 9, ...
            'MarkerFaceColor', [0.85 0.33 0.10], 'MarkerEdgeColor', 'none');
xlabel(ax2, '时间 t (s)', 'FontSize', 10);
ylabel(ax2, '位移 x (m)', 'FontSize', 10);
title(ax2, '位移随时间的变化（红点 = 动画当前时刻）', 'FontSize', 11);
set(ax2, 'FontName', 'Microsoft YaHei', 'FontSize', 10);
xlim(ax2, [0 t_end]);
ylim(ax2, [min(x)*1.15, max(x)*1.15]);

%% ==================== 第 3 步：逐帧更新（动画的核心） ====================
gif_file = 'anim_teach.gif';
if exist(gif_file, 'file'), delete(gif_file); end   % 清掉旧文件，避免append叠加

fprintf('开始播放动画...\n');
tic;
for ii = 1:n_frame
    xc = xq(ii);                       % 这一帧质量块在哪

    % ① 弹簧：重新算螺旋线，改它的坐标
    [xs, ys] = spring_coil(x_wall, xc - blk_w/2, 0, n_coil, coil_am);
    set(hSpring, 'XData', xs, 'YData', ys);

    % ② 质量块：改多边形的顶点
    [bx, by] = block_xy(xc, blk_w, blk_h);
    set(hBlock, 'XData', bx, 'YData', by);

    % ③ 曲线上的红点往前挪
    set(hDot, 'XData', tq(ii), 'YData', xc);

    % ④ 顶部文字更新
    set(hText, 'String', sprintf('t = %.2f s     x = %+.3f m', tq(ii), xc));

    % ⑤ ★ 刷新画面 —— 没有这一句，上面全白改，屏幕上什么都不动
    drawnow;

    % ⑥ 顺手把这一帧存进 GIF
    if mod(ii, gif_step) == 0
        exportgraphics(fig, gif_file, 'Append', true);
    end
end
fprintf('播放完毕，用时 %.2f 秒\n', toc);

%% ==================== 第 4 步：结果文件 ====================
fprintf('GIF 已保存： %s\n', fullfile(pwd, gif_file));

% 顺便把数据存一份
T = table(tq(:), xq(:), 'VariableNames', {'time_s', 'position_m'});
writetable(T, 'anim_teach_数据.csv');

fprintf('\n>>> 想改参数看不同效果，打开 anim_clean.m。\n');

%% ==================== 本地函数 ====================
function [xs, ys] = spring_coil(x1, x2, yc, n_coil, amp)
% 画一根弹簧：x 从 x1 线性走到 x2，y 上下正弦起伏
%   x1,x2 : 弹簧两端的横坐标
%   yc    : 中心线纵坐标
%   n_coil: 圈数
%   amp   : 起伏幅度
    n  = max(30*n_coil, 60);              % 采样点，太少会像折线
    th = linspace(0, 2*pi*n_coil, n);
    xs = linspace(x1, x2, n);
    ys = yc + amp * sin(th);
end

function [bx, by] = block_xy(xc, w, h)
% 给出一个矩形的四个顶点，中心在 (xc, 0)
    bx = xc + [-w/2, w/2, w/2, -w/2];
    by = [-h/2, -h/2, h/2, h/2];
end
