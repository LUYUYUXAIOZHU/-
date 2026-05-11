%% ========================================================================
% untitled2.m — 高检(高频24000Hz)与黄罐(低频500Hz)同点位时频分析对比（整段5分钟）
% ========================================================================
% 功能: 读取同一点位高频(5min)和低频(1h)传感器数据, 截取对应5分钟时段, 时频分析对比
% 传感器:
%   高检H1003 : A45加速度传感器, fs=24000Hz, 灵敏度10.2mV/(m/s²), 5分钟数据
%   黄罐Sta1030: 24位ADC加速度传感器, fs=500Hz, 1小时数据
% ========================================================================

%% ===== 0. 配置参数 =====
clc; clear; close all;



% --- 传感器参数 ---
fs_high = 24000;            % 高检采样率 (Hz)
fs_low  = 500;              % 黄罐采样率 (Hz)
high_sensitivity = 102;    % 高检A45传感器灵敏度 mV/(m/s²)

% --- 时间对齐 (绝对秒数) ---
% 文件起始绝对时间
high_start = 18*3600 + 30*60 + 0;     % 18:30:00 → 66600 秒
low_start  = 18*3600 +  5*60 + 32;    % 18:05:32 → 65132 秒
time_offset = high_start - low_start; % 黄罐数据中对应高检起始的偏移 = 1468 秒

% --- 分析时长 (全5分钟) ---
duration_sec = 5 * 60;                % 300 秒


%% ===== 1. 数据读取 =====
fprintf('==================== 1. 数据读取 ====================\n');

fprintf('(1/2) 读取高频数据 (高检H1003, 24000Hz, 5分钟)...\n');
tic;
[CountData_H, SysParam_H, EnvMon_H, Angle_H, Loc_H] = ZWread_basic_bc("C:\Users\31018\OneDrive\Desktop\高检黄罐对比数据\20260429-1007（高检）\ZW_H1007_20260429183000.zw");
t_load_H = toc;
fprintf('  耗时 %.1f 秒, 数据尺寸 %d x %d (采样点 x 通道)\n', ...
    t_load_H, size(CountData_H,1), size(CountData_H,2));

fprintf('(2/2) 读取低频数据 (黄罐Sta1030, 500Hz, 约1小时)...\n');
tic;
[acc_L_raw, info_L] = MsdRead_basic_gjh("C:\Users\31018\OneDrive\Desktop\高检黄罐对比数据\20260429-1030(黄罐)\Sta1030_L1_P1_CHL1_500_20260429180532.msd");
t_load_L = toc;
fprintf('  耗时 %.1f 秒, 数据尺寸 %d x %d (采样点 x 通道)\n', ...
    t_load_L, size(acc_L_raw,1), size(acc_L_raw,2));

%% ===== 2. 数据预处理与整段截取 =====
fprintf('==================== 2. 整段5分钟截取 ====================\n');

% 2.1 高频数据转换 (Count → 加速度 m/s²)
% 转换公式：加速度(m/s²) = 计数 × 300 × 10^-6 / 灵敏度(mV/(m/s²))
high_acc = (detrend(CountData_H(:,1), 0)) .* 300 .* 1e-6 ./102 ;
fprintf('高频数据完整时长: %.2f 秒 (5分钟), 样本数 = %d\n', ...
    length(high_acc)/fs_high, length(high_acc));

% 2.2 低频数据截取对应5分钟段（绝对时间 18:30:00 ~ 18:35:00）
% 黄罐数据起始为 18:05:32，因此需要跳过 time_offset 秒，然后连续取 duration_sec 秒
idx_low_start = time_offset * fs_low + 1;
idx_low_end   = (time_offset + duration_sec) * fs_low;
low_event = acc_L_raw(idx_low_start : idx_low_end, :);   % 保留所有通道

fprintf('低频对应时段: 相对于黄罐起始 %.2f ~ %.2f 秒 (即5分钟), 样本数 = %d\n', ...
    time_offset, time_offset+duration_sec, size(low_event,1));


%% ===== 3. 时频分析并绘制对比图（全5分钟） =====
fprintf('==================== 3. 时频分析绘图 ====================\n');

% --- 时频分析参数 ---
freq_lim  = [1 250];        % 频率显示范围 [Hz]+
freq_res  = 1;              % 频率分辨率 [Hz]
db_low    = -140;           % 色棒下限 [dB] (可依据实际数据微调)
db_high   = -40;            % 色棒上限 [dB]
figure('Color',[1 1 1], ...
       'DefaultAxesFontSize',25, 'DefaultAxesFontName','SimSun', ...
       'DefaultTextFontSize',15, 'DefaultTextFontName','SimSun');

% --- 高频时频图 ---
sp1 = subplot(211);
pspectrum(high_acc, fs_high, 'spectrogram', ...
    'FrequencyLimits', freq_lim, 'FrequencyResolution', freq_res);
title(''); xlabel(''); colorbar('off');
colormap(sp1, jet);

% --- 低频时频图（取第3通道）---
sp2 = subplot(212);
pspectrum(low_event(:,3), fs_low, 'spectrogram', ...
    'FrequencyLimits', freq_lim, 'FrequencyResolution', freq_res);
title(''); colorbar('off');
colormap(sp2, jet);

% 获取两个子图的位置
pos1 = get(sp1, 'Position');
pos2 = get(sp2, 'Position');

% 统一颜色范围
cmin = -160;   % 您手动设定的下限
cmax = -40;    % 您手动设定的上限
clim(sp1, [cmin cmax]);
clim(sp2, [cmin cmax]);

% 链接坐标轴（共享x/y轴）
linkaxes([sp1 sp2], 'xy');

% 创建共享色棒（放在右侧，覆盖两个子图的高度）
cbarPos = [pos1(1)+pos1(3)+0.02, pos2(2), 0.02, pos1(2)+pos1(4)-pos2(2)];
cbar = colorbar('Position', cbarPos);
ylabel(cbar, '加速度 [dB(m/s^2)]');

% 添加总标题（可选）
sgtitle('高检(24000Hz) 与 黄罐(500Hz) 同点位5分钟时频对比', ...
        'FontSize', 18, 'FontName', 'SimSun');
figure('Color',[1 1 1], ...
       'DefaultAxesFontSize',25, 'DefaultAxesFontName','SimSun', ...
       'DefaultTextFontSize',15, 'DefaultTextFontName','SimSun');

% --- 高频时频图 ---
pspectrum(high_acc, fs_high, 'spectrogram', ...
    'FrequencyLimits', [1 12000], 'FrequencyResolution', freq_res);
title('高检全频率'); xlabel(''); colorbar('off');
colormap(sp1, jet);