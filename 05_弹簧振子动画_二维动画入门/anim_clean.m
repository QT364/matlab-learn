%% 05 · 精简版：弹簧振子的二维动画
%  用法：只改下面"参数区"，然后运行。
%  方程： m*x'' + c*x' + k*x = 0
%  动画原理：循环【外面】建对象拿句柄 → 循环【里面】set() 改数据 → drawnow 刷新
%
%  ★ 想看三种阻尼的区别，只改 c 就行 ★
%      欠阻尼（来回振荡）      c = 0.8
%      临界阻尼（最快归位不振荡） c = 2*sqrt(m*k)  （本例 = 8.944）
%      过阻尼（慢慢爬回去）    c = 20
clear; clc; close all;

% ==================== 参数区（改这里） ====================
% --- 物理参数 ---
m = 1;          % 质量 (kg)
c = 0.8;        % 阻尼系数 (N·s/m)   ← 主要就改它
k = 20;         % 弹簧刚度 (N/m)
x0 = 0.3;       % 初始位移 (m)
v0 = 0;         % 初始速度 (m/s)
t_end = 5;      % 总时长 (s)
fps = 50;       % 帧率（越大越流畅，但越慢）

% --- 输出开关 ---
save_gif = true;    % 要不要导出 GIF（关掉跑得快很多，调试时建议 false）
gif_step = 2;       % 每隔几帧存一次 GIF

% --- 画面尺寸（纯好看，不影响物理）---
x_wall  = -0.6;     % 墙的位置 (m)
blk_w   = 0.2;      % 质量块宽 (m)
blk_h   = 0.2;      % 质量块高 (m)
n_coil  = 8;        % 弹簧圈数
coil_am = 0.05;     % 弹簧起伏幅度 (m)
% ==========================================================

% ---------- 解方程 ----------
rhs = @(t,y) [ y(2) ; (-k*y(1) - c*y(2))/m ];
[t, y] = ode45(rhs, [0 t_end], [x0; v0]);
tq = linspace(0, t_end, round(t_end*fps));  tq = tq(:);
xq = interp1(t, y(:,1), tq);                xq = xq(:);

% ---------- 判断阻尼状态 ----------
zeta = c / (2*sqrt(m*k));
if zeta < 1
    regime = '欠阻尼（会来回振荡）';
elseif abs(zeta-1) < 1e-6
    regime = '临界阻尼（最快归位、不振荡）';
else
    regime = '过阻尼（慢慢爬回去，不振荡）';
end
fprintf('m=%.3g  c=%.3g  k=%.3g   →   ζ = %.3f\n', m, c, k, zeta);
fprintf('%s\n', regime);
fprintf('共 %d 帧\n', numel(tq));

% ---------- 建画布（★ 只建一次） ----------
fig = figure('Position', [100 100 900 620], 'Color', 'w');

ax1 = subplot(2,1,1); hold(ax1,'on'); box(ax1,'on');
axis(ax1, [x_wall-0.25, max(max(xq),0)+0.40, -0.45, 0.45]);
set(ax1, 'XTick',[], 'YTick',[], 'FontName','Microsoft YaHei');
title(ax1, sprintf('弹簧振子动画   (ζ = %.3f  %s)', zeta, regime), 'FontSize', 12);
plot(ax1, [x_wall x_wall], [-0.28 0.28], 'k-', 'LineWidth', 6);
plot(ax1, [0 0], [-0.28 0.28], 'k:', 'LineWidth', 1);

[xs, ys] = spring_coil(x_wall, x0-blk_w/2, 0, n_coil, coil_am);
hSpring = plot(ax1, xs, ys, '-', 'Color',[0.35 0.35 0.35], 'LineWidth', 1.8);

[bx, by] = block_xy(x0, blk_w, blk_h);
hBlock = patch(ax1, 'XData',bx, 'YData',by, ...
               'FaceColor',[0.20 0.45 0.75], 'EdgeColor',[0.10 0.25 0.45], 'LineWidth',1.5);

hText = text(ax1, mean([x_wall, max(xq)]), 0.33, '', 'FontSize', 11, ...
             'HorizontalAlignment','center', 'FontWeight','bold', 'Color',[0.85 0.33 0.10]);

ax2 = subplot(2,1,2); hold(ax2,'on'); grid(ax2,'on'); box(ax2,'on');
plot(ax2, t, y(:,1), '-', 'Color',[0.75 0.75 0.75], 'LineWidth', 1);
hDot = plot(ax2, tq(1), xq(1), 'o', 'MarkerSize', 9, ...
            'MarkerFaceColor',[0.85 0.33 0.10], 'MarkerEdgeColor','none');
xlabel(ax2,'时间 t (s)'); ylabel(ax2,'位移 x (m)');
title(ax2, '位移随时间的变化');
set(ax2, 'FontName','Microsoft YaHei');
xlim(ax2, [0 t_end]);

% ---------- 逐帧更新 ----------
gif_file = 'anim_clean.gif';
if save_gif && exist(gif_file,'file'), delete(gif_file); end

for ii = 1:numel(tq)
    xc = xq(ii);

    [xs, ys] = spring_coil(x_wall, xc-blk_w/2, 0, n_coil, coil_am);
    set(hSpring, 'XData', xs, 'YData', ys);

    [bx, by] = block_xy(xc, blk_w, blk_h);
    set(hBlock, 'XData', bx, 'YData', by);

    set(hDot, 'XData', tq(ii), 'YData', xc);
    set(hText, 'String', sprintf('t = %.2f s     x = %+.3f m', tq(ii), xc));

    drawnow;                                    % ★ 没有这句就不会动

    if save_gif && mod(ii, gif_step)==0
        exportgraphics(fig, gif_file, 'Append', true);
    end
end

if save_gif
    fprintf('GIF 已保存： %s\n', fullfile(pwd, gif_file));
end

% ---------- 本地函数 ----------
function [xs, ys] = spring_coil(x1, x2, yc, n_coil, amp)
    n  = max(30*n_coil, 60);
    th = linspace(0, 2*pi*n_coil, n);
    xs = linspace(x1, x2, n);
    ys = yc + amp*sin(th);
end

function [bx, by] = block_xy(xc, w, h)
    bx = xc + [-w/2, w/2, w/2, -w/2];
    by = [-h/2, -h/2, h/2, h/2];
end
