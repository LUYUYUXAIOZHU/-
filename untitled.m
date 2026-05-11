
%输出图的标准格式
figure('Color',[1 1 1],'DefaultAxesFontSize',25,'DefaultAxesFontName','SimSun','DefaultTextFontSize',25,'DefaultTextFontName','SimSun');%设置出图的字号和字体
set(gcf,'position',[15,50,1900,940],'color',[1 1 1])%设置当前图像位置和背景颜色白(前两个100是出图在屏幕上的位置，640是图长度，480是图高度)
plot(toto(:,1)/1e3,toto(:,2),'r--','DisplayName','电导G','linewidth',2);hold on;%横轴数除以1000、红虚线、图例名称、线宽
plot(toto(:,1)/1e3,toto(:,3),'b.-','DisplayName','电纳B','linewidth',2);%横轴数除以1000、蓝实线、图例名称、线宽
legend;xlabel('频率/kHz');ylabel('电导 电纳（单位：西门子s）/ms');title('发射换能器频响特性曲线');grid on;
box on; % 确保图的外框线
axis([350 12000 0.2 5]); % 限定figure的显示范围[X轴下限值 X轴上限值 Y轴下限值 Y轴上限值]
set(gca,'xtick',[350 2000:2000:12000],'ytick',[0.2 0.5:0.5:5]); % 设定figure的刻度值，确保显示出首末端点值
saveas(gcf,'SAMPLEIMAGE.png')%保存图片(当前的路径)

sgtitle('1004'); % 总标题

% 指定要显示自定义刻度的点位置
tickPositions = [1, 12, 24, 36, 48, 60, 72, 84, 96, 108, 120, 132];
% 定义这些位置对应的刻度标签
tickLabels = {'10.30-22:05', '10.30-23:00'...
    '10.31-00:00', '10.31-01:00', '10.31-02:00', '10.31-03:00', '10.31-04:00', '10.31-05:00', '10.31-06:00', '10.31-07:00', '10.31-08:00', '10.31-09:00'};

%加载某文件夹里所有的mat文件
folderPath = "D:\公\发给xkj的截取的车辆经过和地铁经过信号";
matFiles = dir(fullfile(folderPath, '*.mat'));
for k = 1:length(matFiles)
    fileName = matFiles(k).name;
    filePath = fullfile(folderPath, fileName);
    load(filePath);
end

% mat保存为txt
dlmwrite('1.27日10点53黄598Z分量铅球1.5秒.txt',original_data);%默认保存到当前文件夹(即左边显示的)

% 符合国标的横纵坐标轴端点显示(假设末点为534)
figure;
set(gca,'xlim',[1 534]);%设置横轴始末点1和534
set(gca,'xtick',[0 1 50:50:500 534]);%设置横轴显示点0、1、50到500每50、534

% 公式fft:
fs = 2000;%设置可变参量：采样频率/Hz
N = length(data);    data_nama = data;
fft_nama = fft(data_nama);    fft_nama = abs(fft_nama(1 : N/2 + 1)); % fft
fft_nama = 10*log10(fft_nama);%dB
axis_f = (0 : N/2)*(fs/N);%频率轴
figure;plot(axis_f,fft_nama,'DisplayName','原始数据频响'); hold on;%x轴线性输出
legend;xlabel('Hz');ylabel('dB');grid on;axis([0 100 -inf inf]);

% 不同分辨率设置下的fft
N = length(data); %数据长度
fs = 256000; %采样频率
N1 = 2^21;                  N2 = 2^22;                  N3 = 2^24;
X1 = fft(data_1,N1);        X2 = fft(data_1,N2);        X3 = fft(data_1,N3);
freq1 = (0:N1/2)*fs/N1;     freq2 = (0:N2/2)*fs/N2;     freq3 = (0:N3/2)*fs/N3; 
p1 = smoothdata(10*log10(abs(X1(1:N1/2+1))),'movmean',10000);
p2 = smoothdata(10*log10(abs(X2(1:N2/2+1))),'movmean',10000);
p3 = smoothdata(10*log10(abs(X3(1:N3/2+1))),'movmean',10000);
figure('color',[1 1 1]);
plot(freq1, p1, 'k-','color',[.8 0 0],'LineWidth',1); hold on;
plot(freq2, p2, 'k-','color',[0 0.7 0],'LineWidth',1); hold on;
plot(freq3, p3, 'k-','color',[.6 .6 0],'LineWidth',1);
legend('N=2^{21}','N=2^{22}','N=2^{24}'); title('不同N值的FFT变换'); xlabel('频率（Hz）'); ylabel('幅值（dB）');

% 功率谱密度的pwelch方法
[p,f] = pwelch(data,hamming(segment),overlap,segment,fs);%由welch法计算功率谱密度
p = 10*log10(p);
%  p = smoothdata(p,'sgolay',10*s1); % 平滑
semilogx(f,p,'color',[0.5 0.5 0.5])%x轴对数输出
xlabel('频率/Hz');ylabel('幅值/dB');grid on;axis([0 fs/2 -inf inf]);

% 巴特沃斯滤波
[b,a] = butter(2,1/(fs/2),'high');%设置butterworth滤波器参数（阶数，截止频率/(采样频率/2)，'高通'）
data_filt = filter(b,a,data_delmean);


% 横轴时间轴的设置
axis_x = (1:7200000)./fs; % 以秒为单位的横轴（匹配时频图），则除以每秒的点数
axis_x = (1:7200000)./(60.*fs); % 以分钟为单位的横轴（匹配时频图），则除以每分钟的点数
axis_x = (1:7200000)./7200000; % 以小时为单位的横轴（匹配时频图），则除以每小时的点数

% 去均值、去趋势（极低频）
data_delmean = detrend(show,0);%去均值
[b,a] = butter(2,1/(fs/2),'high');%设置butterworth滤波器参数（阶数，截止频率/(采样频率/2)，'高通'）
data_filt = filter(b,a,data_delmean);

% 时频分析
figure('color',[1 1 1]); colormap jet; % 应用jet颜色映射
pspectrum(data, fs, 'spectrogram', 'FrequencyLimits', [1 1000], 'FrequencyResolution', 1);
title('时频图'); % 更改pspectrum自动生成的标题
% clim([-160 -30]); % 手动设置色棒范围
cbar = colorbar; % 创建色棒
ylabel(cbar, '加速度 [dB(m/s^{2})]');
% 对每张时频图设置需要的刻度和标签：先pspectrum生成默认的时频图并观察单位，然后用lim限定显示范围，再用ticks设置刻度位置，最后用ticklabels填写刻度数字
% 以下面的代码为例：默认生成了x轴为分钟、y轴为kHz的时频图，由下面的代码改为了x轴为秒、y轴为Hz的时频图。
xlim([0 3]); xticks(0:0.5:3); xticklabels({'0','30','60','90','120','150','180'}); xlabel('时间');
ylim([0 1]); yticks(0:0.2:1); yticklabels({'0','200','400','600','800','1000'}); ylabel('频率');

% 字符段格式的多位上标表示：
% 以标注legend函数为例：
% 上标：legend('N=2^{11}','N=2^{12}','N=2^{14}');
% 下标：legend('N=2_{11}','N=2_{12}','N=2_{14}');

% 把矩阵以热力图形式输出，以及色棒反转
figure('Name','NS相关系数','color',[1 1 1]);
string_name_x = {'2007','2008','2009','2010','2011','2012'};
string_name_y = {'2007','2008','2009','2010','2011','2012'};
figure('Name','EW相关系数','color',[1 1 1]);
h = heatmap(string_name_x,string_name_y,datamatrix); h.Title = 'EW相关系数';
cmap = colormap('cool'); cmap = cmap(end:-1:1, :); colormap(cmap);
% h.CellLabelColor = "none" %不显示数字

% line指令画直线
figure;semilogx(f,Y);grid on;hold on;
pl = line([f_gate f_gate],[0 max(Y)]); % 画直线的两点的[横坐标1 横坐标2]，[纵坐标1 纵坐标2]
pl.Color = 'red'; pl.LineWidth = 1; pl.LineStyle = '--';
legend(pl,['临界频率',num2str(f_gate),'Hz'],'Location','south');
legend('boxoff'); % 去除图例的边框

% 多条曲线同步扩缩横坐标
linkaxes([sp1 sp2],'x');

% 曲线不透明度设置
figure('DefaultAxesFontSize',12,'DefaultAxesFontName','Microsoft Yahei');
h1 = plot(f,p(:,1));hold on;
h2 = plot(f,p(:,2));hold on;
     plot(f,p(:,3));
legend('实际NS方向(高频有误)','实际EW方向(高频有误)','实际UD方向');
h1.Color(4)=0.1;  h2.Color(4)=0.1; % 设置透明度
xlabel('频率/Hz');ylabel('PSD(Count)的比例');grid on;axis([350 12000 0.2 5]);

% 添加一层略透明的矩形蒙版使有效部分更突出，其中矩形'Position'[左下点横坐标，左下点纵坐标，矩形长度，矩形高度]
figure;
plot(f,y); hold on;
h = rectangle('Position',[0,-1,12000,2],'EdgeColor','none','FaceColor','w'); h.FaceColor(4) = 0.8; % 添加一层略透明的矩形蒙版使有效部分更突出
grid on; title('X轴灵敏度与Y轴灵敏度的绝对比值'); axis([0 12000 -3 3]); set(gca,'ytick',-20:1:20);

alldata1 = alldata(:,1:5);

% 加载某数据并在工作区中重命名其为data
data = load('');  fields = fieldnames(data);  data = data.(fields{1}); 

%% 两张时频图统一色棒
figure('Color',[1 1 1],'DefaultAxesFontSize',25,'DefaultAxesFontName','SimSun','DefaultTextFontSize',25,'DefaultTextFontName','SimSun');
sp1 = subplot(211); colormap jet; pspectrum(data_1, fs, 'spectrogram', 'FrequencyLimits', [1 12000], 'FrequencyResolution', 200); title(''); xlabel(''); colorbar('off'); % 关闭默认色棒
sp2 = subplot(212); colormap jet; pspectrum(data_2, fs, 'spectrogram', 'FrequencyLimits', [1 12000], 'FrequencyResolution', 200); title(''); colorbar('off'); % 关闭默认色棒

% 获取两个频谱图的数据范围，确定色棒范围，需要从两个频谱图中提取数据来确定最小最大值。这里使用一个通用的方法：获取两个子图的caxis范围
cax1 = clim(sp1);   cax2 = clim(sp2);
cmin = min(cax1(1), cax2(1)); if cmin == -Inf, cmin = -40;end %%%%%%%%%%%%%%%%%%%%%% 此处多试几次，为颜色设置一个下限，否则经常无法统一
cmax = max(cax1(2), cax2(2)); % cmax = 60; % 必要时为了图好看上限也直接设
clim(sp1, [cmin cmax]);    clim(sp2, [cmin cmax]); % 统一设置两个频谱图的颜色范围
linkaxes([sp1 sp2],'xy'); % 链接坐标轴

pos1 = get(sp1, 'Position');    pos2 = get(sp2, 'Position'); % 调整子图位置，为共享色棒腾出空间：获取当前子图位置并调整
newWidth = 0.85; % 设置新的宽度（减少一点，给色棒留空间）：原宽度的85%
pos1(3) = pos1(3) * newWidth;   pos2(3) = pos2(3) * newWidth;
pos1(1) = 0.05; pos1(3) = 0.85; % 新设置子图尺寸
pos2(1) = 0.05; pos2(3) = 0.85;

set(sp1, 'Position', pos1);     set(sp2, 'Position', pos2); % 重新设置子图位置
cbarPos = [pos1(1)+pos1(3)+0.02, pos2(2), 0.02, pos1(2)+pos1(4)-pos2(2)]; % 新建共享色棒位置：右侧，覆盖三个子图的高度
cbar = colorbar('Position', cbarPos); % 创建色棒并设置位置
ylabel(cbar, 'Voltage [dB(mV)]'); % 设置色棒标签
%%

% 绘图颜色选用
colors = [
    0.00  0.45  0.74   % 柔和蓝
    0.85  0.33  0.10   % 陶土橙
    0.47  0.67  0.19   % 橄榄绿
    0.49  0.18  0.56   % 深紫
    0.64  0.08  0.18   % 酒红
    0.30  0.75  0.93   % 调整后的浅青（降低亮度）
    0.93  0.69  0.13   % 琥珀黄
    0.40  0.40  0.40   % 中性灰（第八条线补充色）
];

% 高检把Count值变为加速度
Adata = (detrend(CountData1003(:,direction),0)).*300.*10^(-6)./102; % 最后的102是mV/(m/s^2)，B18传感器是102，A45传感器是10.2

% 蓝罐把Count值变为速度
Vdata = (detrend(namadata(:,direction),0))./(2^23)./120;

% 把速度域对时间求导，变到加速度域
fs = 500;
a0 = white_num6_2am_13min01s_last60s;
for i = 1 : 3
    a0(:,i) = gradient(a0(:,i))*fs;
end

% 把加速度域对时间求积分，变到速度域
fs = 500;
a0 = white_num6_2am_13min01s_last60s;
for i = 1 : 3
    a0(:,i) = cumtrapz(a0(:,i))/fs;
end