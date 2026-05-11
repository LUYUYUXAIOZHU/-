%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 完整MATLAB代码：信号处理+标准化绘图+时频分析+数据转换
% 适用场景：振动/声学/电信号分析（含FFT、滤波、时频图、国标出图等）
% 使用说明：替换代码中「模拟数据」部分为你的真实数据路径/变量即可
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% ====================== 1. 环境初始化 ======================
clear; clc; close all;  % 清空变量/命令行/关闭旧图
rng(123);               % 固定随机种子（便于复现）

%% ====================== 2. 模拟测试数据（替换为你的真实数据） ======================
% 2.1 基础绘图数据（电导/电纳示例）
fs_plot = 1000;         % 采样频率
t_plot = linspace(350, 12000, 1000); % X轴：频率(Hz)
G = 0.2 + 4.8*sin(2*pi*t_plot/5000); % 电导G（模拟数据）
B = 0.2 + 4.8*cos(2*pi*t_plot/5000); % 电纳B（模拟数据）
toto = [t_plot', G', B'];            % 组合矩阵（列1：频率，列2：G，列3：B）

% 2.2 信号处理测试数据（振动加速度示例）
fs = 25600;             % 采样频率(Hz)
t = 0:1/fs:10-1/fs;     % 时间轴(10秒)
f_signal = 500;         % 信号主频
data = 0.5*sin(2*pi*f_signal*t) + 0.1*randn(size(t)); % 含噪声的正弦信号
data_1 = data + 0.2*sin(2*pi*800*t); % 时频图子图1数据
data_2 = data + 0.2*sin(2*pi*1200*t);% 时频图子图2数据
CountData1003 = randi([-1000,1000], length(t), 3); % Count值模拟数据
namadata = randi([0,2^23], length(t), 3);           % 蓝罐Count数据

% 2.3 热力图测试数据（相关系数矩阵）
datamatrix = rand(6);   % 6x6相关系数矩阵
datamatrix = (datamatrix + datamatrix')/2; % 对称化

%% ====================== 3. 标准化绘图（国标格式） ======================
% 3.1 基础画布设置（宋体/字号/背景/尺寸）
figure('Color',[1 1 1],...
    'DefaultAxesFontSize',25,...    % 坐标轴字号
    'DefaultAxesFontName','SimSun',... % 宋体
    'DefaultTextFontSize',25,...
    'DefaultTextFontName','SimSun');
set(gcf,'position',[15,50,1900,940],'color',[1 1 1]); % 位置+白色背景

% 3.2 绘制曲线（红虚线+蓝点线）
plot(toto(:,1)/1e3,toto(:,2),'r--','DisplayName','电导G','linewidth',2);hold on;
plot(toto(:,1)/1e3,toto(:,3),'b.-','DisplayName','电纳B','linewidth',2);

% 3.3 图表标注（图例/坐标轴/标题/网格）
legend('Location','best');          % 最优位置显示图例
xlabel('频率/kHz');                 % X轴标签
ylabel('电导 电纳（单位：西门子s）/ms'); % Y轴标签
title('发射换能器频响特性曲线');     % 子标题
sgtitle('1004');                    % 总标题
grid on; box on;                    % 网格+外框

% 3.4 坐标轴范围与刻度（国标要求：显示首尾端点）
axis([350/1e3 12000/1e3 0.2 5]);    % 频率转kHz
set(gca,...
    'xtick',[350 2000:2000:12000]/1e3,... % X轴刻度（kHz）
    'ytick',[0.2 0.5:0.5:5]);            % Y轴刻度

% 3.5 保存图片
saveas(gcf,'SAMPLEIMAGE.png');      % 保存到当前路径

%% ====================== 4. 数据加载与保存 ======================
% 4.1 批量加载.mat文件（示例路径，替换为你的真实路径）
folderPath = pwd; % 当前路径（替换为你的文件夹）
matFiles = dir(fullfile(folderPath, '*.mat')); % 获取所有.mat文件
if ~isempty(matFiles)
    for k = 1:length(matFiles)
        filePath = fullfile(folderPath, matFiles(k).name);
        load(filePath); % 加载文件（变量名与文件内一致）
    end
end

% 4.2 加载.mat文件并统一重命名为data
save('temp_data.mat','data'); % 保存临时测试文件
data = load('temp_data.mat'); 
fields = fieldnames(data);    
%data = data.(fields{1});      % 统一命名为data
data=CountData();
% 4.3 保存矩阵为txt
dlmwrite('测试数据.txt',data(1:100)); % 保存前100个点

%% ====================== 5. 信号处理（FFT/滤波/微积分/PSD） ======================
% 5.1 基础FFT（含dB转换）
N = length(data);                  % 数据长度
fft_data = fft(data);              % FFT变换
fft_data = abs(fft_data(1:N/2+1)); % 正频率幅值
fft_dB = 10*log10(fft_data+eps);   % dB转换（+eps避免log(0)）
freq_axis = (0:N/2)*(fs/N);        % 频率轴

% 绘制FFT结果
figure('Color',[1 1 1]);
plot(freq_axis, fft_dB,'DisplayName','原始数据频响','LineWidth',1.5); 
hold on; legend; xlabel('频率/Hz'); ylabel('幅值/dB'); grid on;
axis([0 2000 -40 20]); % 限定频率范围（0-2000Hz）

% 5.2 不同补零长度的FFT（提高分辨率）
N1 = 2^12; N2 = 2^14; N3 = 2^16;   % 补零长度（降低计算量，便于测试）
X1 = fft(data,N1); X2 = fft(data,N2); X3 = fft(data,N3);
freq1 = (0:N1/2)*fs/N1; freq2 = (0:N2/2)*fs/N2; freq3 = (0:N3/2)*fs/N3;

% 幅值平滑+dB转换
p1 = smoothdata(10*log10(abs(X1(1:N1/2+1))+eps),'movmean',100);
p2 = smoothdata(10*log10(abs(X2(1:N2/2+1))+eps),'movmean',100);
p3 = smoothdata(10*log10(abs(X3(1:N3/2+1))+eps),'movmean',100);

% 绘制不同N值的FFT
figure('Color',[1 1 1]);
plot(freq1, p1, 'color',[0.85 0.33 0.10],'LineWidth',1.5,'DisplayName','N=2^{12}'); hold on;
plot(freq2, p2, 'color',[0.00 0.45 0.74],'LineWidth',1.5,'DisplayName','N=2^{14}');
plot(freq3, p3, 'color',[0.47 0.67 0.19],'LineWidth',1.5,'DisplayName','N=2^{16}');
legend('boxoff'); xlabel('频率/Hz'); ylabel('幅值/dB'); 
title('不同补零长度的FFT对比'); grid on;

% 5.3 巴特沃斯高通滤波
[b,a] = butter(2,500/(fs/2),'high'); % 2阶高通，截止频率500Hz
data_delmean = detrend(data,0);      % 去均值
data_filt = filtfilt(b,a,data_delmean); % 零相位滤波（避免相位偏移）

% 5.4 速度↔加速度转换
% 速度→加速度（梯度求导）
data_vel = cumtrapz(data)/fs; % 先积分得到速度（模拟）
data_acc = gradient(data_vel)*fs;    % 梯度求导→加速度

% 加速度→速度（累积积分）
data_vel2 = cumtrapz(data)/fs;       % 积分→速度

% 5.5 Welch法功率谱密度（PSD）
segment = 1024; overlap = 512;       % 分段长度/重叠长度
[p,f] = pwelch(data,hamming(segment),overlap,segment,fs); % PSD计算
p_dB = 10*log10(p+eps);              % dB转换

% 绘制PSD（对数X轴）
figure('Color',[1 1 1]);
semilogx(f,p_dB,'color',[0.5 0.5 0.5],'LineWidth',1.5);
xlabel('频率/Hz'); ylabel('PSD/dB'); grid on;
axis([10 fs/2 -60 10]); title('Welch法功率谱密度');

%% ====================== 6. 时频分析（pspectrum） ======================
% 6.1 基础时频图
figure('Color',[1 1 1]); colormap jet;
pspectrum(data, fs, 'spectrogram',...
    'FrequencyLimits', [100 2000],...  % 频率范围
    'FrequencyResolution', 50);        % 频率分辨率
title('时频图（原始数据）');
cbar = colorbar; ylabel(cbar, '加速度 [dB(m/s^{2})]');
clim([-40 10]); % 色棒范围

% 自定义刻度（X轴秒→标签，Y轴Hz）
xlim([0 2]); xticks(0:0.5:2); xticklabels({'0','0.5','1.0','1.5','2.0'}); xlabel('时间/秒');
ylim([100 2000]); yticks(100:500:2000); ylabel('频率/Hz');

% 6.2 多子图时频图+统一色棒
figure('Color',[1 1 1],'DefaultAxesFontSize',16,'DefaultAxesFontName','SimSun');
% 子图1
sp1 = subplot(211); colormap jet; 
pspectrum(data_1, fs, 'spectrogram', 'FrequencyLimits', [100 2000], 'FrequencyResolution', 50); 
title('数据1时频图'); xlabel(''); colorbar('off');
% 子图2
sp2 = subplot(212); colormap jet; 
pspectrum(data_2, fs, 'spectrogram', 'FrequencyLimits', [100 2000], 'FrequencyResolution', 50); 
title('数据2时频图'); colorbar('off');

% 统一色棒范围
cax1 = clim(sp1); cax2 = clim(sp2);
cmin = min(cax1(1), cax2(1)); if cmin == -Inf, cmin = -40; end
cmax = max(cax1(2), cax2(2)); if cmax == Inf, cmax = 10; end
clim(sp1, [cmin cmax]); clim(sp2, [cmin cmax]);
linkaxes([sp1 sp2],'xy'); % 同步坐标轴

% 调整子图位置+添加共享色棒
pos1 = get(sp1, 'Position'); pos2 = get(sp2, 'Position');
pos1(1) = 0.08; pos1(3) = 0.8; pos2(1) = 0.08; pos2(3) = 0.8;
set(sp1, 'Position', pos1); set(sp2, 'Position', pos2);
cbarPos = [pos1(1)+pos1(3)+0.02, pos2(2), 0.02, pos1(2)+pos1(4)-pos2(2)];
cbar = colorbar('Position', cbarPos);
ylabel(cbar, '幅值 [dB]');

%% ====================== 7. 图形美化（配色/透明度/热力图） ======================
% 7.1 专业配色定义
colors = [
    0.00  0.45  0.74; % 柔和蓝
    0.85  0.33  0.10; % 陶土橙
    0.47  0.67  0.19; % 橄榄绿
    0.49  0.18  0.56; % 深紫
    0.64  0.08  0.18; % 酒红
    0.30  0.75  0.93; % 浅青
    0.93  0.69  0.13; % 琥珀黄
    0.40  0.40  0.40; % 中性灰
];

% 7.2 曲线透明度示例
figure('Color',[1 1 1]);
h1 = plot(f,p_dB,'color',colors(1,:),'LineWidth',1.5,'DisplayName','PSD'); hold on;
h2 = plot(f,smoothdata(p_dB,'movmean',50),'color',colors(2,:),'LineWidth',1.5,'DisplayName','平滑PSD');
h1.Color(4) = 0.5; % 50%透明度
h2.Color(4) = 0.8; % 80%透明度
legend('boxoff'); xlabel('频率/Hz'); ylabel('PSD/dB'); grid on;

% 7.3 透明矩形蒙版
hold on;
h_rect = rectangle('Position',[100,-60,1000,70],'EdgeColor','none','FaceColor','w');
h_rect.FaceColor(4) = 0.7; % 70%不透明白色蒙版

% 7.4 热力图（相关系数）
figure('Name','EW相关系数','color',[1 1 1]);
string_name_x = {'2007','2008','2009','2010','2011','2012'};
string_name_y = {'2007','2008','2009','2010','2011','2012'};
h = heatmap(string_name_x,string_name_y,datamatrix); 
h.Title = 'EW相关系数';
% 颜色反转
cmap = colormap('cool'); cmap = cmap(end:-1:1, :); colormap(cmap);

%% ====================== 8. 单位转换（Count→物理量） ======================
% 8.1 Count→加速度（高检传感器）
direction = 1; % 通道1
Adata = (detrend(CountData1003(:,direction),0)).*300.*10^(-6)./102;

% 8.2 Count→速度（蓝罐传感器）
Vdata = (detrend(namadata(:,direction),0))./(2^23)./120;

%% ====================== 9. 实用技巧 ======================
% 9.1 绘制临界频率辅助线
figure('Color',[1 1 1]);
semilogx(f,p_dB,'color',colors(8,:),'LineWidth',1.5); grid on; hold on;
f_gate = 1000; % 临界频率
pl = line([f_gate f_gate],[min(p_dB) max(p_dB)]);
pl.Color = 'red'; pl.LineWidth = 1.5; pl.LineStyle = '--';
legend(pl,['临界频率 ',num2str(f_gate),'Hz'],'Location','south');
legend('boxoff');

% 9.2 上下标示例
figure('Color',[1 1 1]);
plot(freq1,p1,'DisplayName','N=2^{12}','LineWidth',1.5); hold on;
plot(freq2,p2,'DisplayName','N=2_{14}','LineWidth',1.5);
legend('Location','best'); xlabel('频率/Hz'); ylabel('幅值/dB');

fprintf('代码运行完成！所有结果已保存/显示。\n');