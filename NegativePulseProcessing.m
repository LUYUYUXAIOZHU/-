% 注意事项：本代码基于存储负脉冲的强规律性的先验规则对Count单位的数据进行了综合修复，修复过程可能会造成信息与能量的丢失，故仅推荐在进行数据分析时认为每0.1s一次的由存储过程引起的
% 负脉冲集群段造成了明显影响的情况下启用本代码。

% CountData = countdata;

tic;
CountData_Handled = HandleData(CountData(:,3));
toc;


% %%
% % figure('Color',[1 1 1],'DefaultAxesFontSize',12,'DefaultAxesFontName','Microsoft Yahei','position',[15,50,1900,940]);
% figure('Color',[1 1 1],'DefaultAxesFontSize',12,'DefaultAxesFontName','Microsoft Yahei');
% % 子图1：原始波形
% sp1 = subplot(3,1,1); 
% plot((1:length(CountData))/24000,detrend(CountData,0),'LineWidth',1.5); 
% hold on; 
% plot((1:length(CountData_Handled))/24000,detrend(CountData_Handled,0),'LineWidth',0.5);
% grid on; 
% legend('原始波形','处理后波形'); title('存储过程负脉冲的处理效果展示');
% 
% % 子图2：原始数据频谱图
% sp2 = subplot(3,1,2);
% colormap jet;
% pspectrum(detrend(CountData,0), 24000, 'spectrogram', 'FrequencyLimits', [1 12000], 'FrequencyResolution', 200);
% title('原始数据时频图'); xlabel(''); % 更改pspectrum自动生成的标题，不显示X轴标签
% colorbar('off'); % 关闭默认色棒
% 
% % 子图3：处理后数据频谱图
% sp3 = subplot(3,1,3);
% colormap jet;
% pspectrum(detrend(CountData_Handled,0), 24000, 'spectrogram', 'FrequencyLimits', [1 12000], 'FrequencyResolution', 200);
% title('处理后数据时频图'); % 更改pspectrum自动生成的标题
% colorbar('off'); % 关闭默认色棒
% 
% % 获取两个频谱图的数据范围，确定色棒范围
% % 需要从两个频谱图中提取数据来确定最小最大值
% % 这里使用一个通用的方法：获取两个子图的caxis范围
% cax1 = clim(sp2);
% cax2 = clim(sp3);
% cmin = min(cax1(1), cax2(1));if cmin == -Inf, cmin = -40;end
% cmax = max(cax1(2), cax2(2));%cmax = 60;
% 
% % 统一设置两个频谱图的颜色范围
% clim(sp2, [cmin cmax]);
% clim(sp3, [cmin cmax]);
% 
% % 链接坐标轴
% linkaxes([sp1 sp2 sp3],'x'); 
% linkaxes([sp2 sp3],'xy');
% 
% % 调整子图位置，为共享色棒腾出空间
% % 获取当前子图位置并调整
% pos1 = get(sp1, 'Position');
% pos2 = get(sp2, 'Position');
% pos3 = get(sp3, 'Position');
% 
% % 设置新的宽度（减少一点，给色棒留空间）
% newWidth = 1; % 原宽度的85%
% pos1(3) = pos1(3) * newWidth;
% pos2(3) = pos2(3) * newWidth;
% pos3(3) = pos3(3) * newWidth;
% 
% pos1(1) = 0.05; pos1(3) = 0.85;
% pos2(1) = 0.05; pos2(3) = 0.85;
% pos3(1) = 0.05; pos3(3) = 0.85;
% 
% % 重新设置子图位置
% set(sp1, 'Position', pos1);
% set(sp2, 'Position', pos2);
% set(sp3, 'Position', pos3);
% 
% % 创建共享色棒
% % 位置：右侧，覆盖三个子图的高度
% cbarPos = [pos1(1)+pos1(3)+0.02, pos3(2), 0.02, pos1(2)+pos1(4)-pos3(2)];
% 
% % 创建色棒并设置位置
% cbar = colorbar('Position', cbarPos);
% 
% % 设置色棒标签
% % ylabel(cbar, 'Power/Frequency (dB/Hz)');

%% 主函数，以2s为段长处理
function CountData_Handled = HandleData(CountData)
% 获取采样率相关参数
fs = 24000;  % 采样率
segmentLength = 2 * fs;  % 每段长度（2秒）

% 获取数据长度
dataLength = length(CountData);

% 情况1：数据长度小于一个完整段
if dataLength < segmentLength
    fprintf('注意：数据长度小于2s，负脉冲处理效果可能不理想');
    countdata = CountData;
    % 直接处理整个数据
    countdata_handled = A0(countdata);
    CountData_Handled = countdata_handled;
    return;
end

% 情况2：数据长度大于等于一个完整段
% 初始化输出数据
CountData_Handled = zeros(size(CountData));

% 计算完整段数量
numFullSegments = floor(dataLength / segmentLength);
remainder = mod(dataLength, segmentLength);

% 处理逻辑
if remainder == 0
    % 情况2a：数据长度正好是整数倍
    for i = 1:numFullSegments
        startIdx = (i-1) * segmentLength + 1;
        endIdx = i * segmentLength;
        
        % 提取当前段
        segment = CountData(startIdx:endIdx);
        
        % 处理当前段
        segment_handled = A0(segment);
        
        % 替换回原位置
        CountData_Handled(startIdx:endIdx) = segment_handled;
    end
else
    % 情况2b：有剩余数据
    if numFullSegments == 1
        % 只有一段完整数据加上剩余数据
        % 将最后一段与倒数第二段（即第一段）连在一起处理
        startIdx = 1;
        endIdx = dataLength;
        
        % 提取整个数据（合并处理）
        segment = CountData(startIdx:endIdx);
        
        % 处理合并段
        segment_handled = A0(segment);
        
        % 替换回原位置
        CountData_Handled(startIdx:endIdx) = segment_handled;
    else
        % 处理前面的完整段（除了最后两个段）
        for i = 1:(numFullSegments - 2)
            startIdx = (i-1) * segmentLength + 1;
            endIdx = i * segmentLength;
            
            % 提取当前段
            segment = CountData(startIdx:endIdx);
            
            % 处理当前段
            segment_handled = A0(segment);
            
            % 替换回原位置
            CountData_Handled(startIdx:endIdx) = segment_handled;
        end
        
        % 处理最后两个段（合并处理）
        % 倒数第二段的起始索引
        startIdx = (numFullSegments - 2) * segmentLength + 1;
        % 最后一段的结束索引
        endIdx = dataLength;
        
        % 提取合并段（倒数第二段和最后一段）
        segment = CountData(startIdx:endIdx);
        
        % 处理合并段
        segment_handled = A0(segment);
        
        % 替换回原位置
        CountData_Handled(startIdx:endIdx) = segment_handled;
    end
end
end
%% 去均值后按顺序使用函数A1~A8
function countdata_handled = A0(countdata)
    countdata = detrend(countdata,0);
    DROP_groups = FindNegativePulsePoint(countdata);
    filtered_range = FindAbnormalSegment(DROP_groups , countdata);
    bandpassdata = BandpassLowestEnergy500Hz(countdata);
    peakPositions = SlidingEnergyWindow(bandpassdata,countdata);
    freqhandrange = FindFreqHandRange(peakPositions,countdata);
    freqhandle_locations = FindFinalFreqHandleRange(filtered_range , freqhandrange);
    countdata_Elevated = RefindElevateNegativePulsePoint(countdata , filtered_range);
    countdata_handled = FreqSeparate_Shrink_Joint(freqhandle_locations , countdata_Elevated);
end
%% A1
function DROP_groups = FindNegativePulsePoint(countdata)
segment_length = 600; % 找异常点(陡降-陡升组)时的窗口大小，主要影响阈值因子的差分标准差
recovery_window = 2; % 陡升检测窗口大小点数，【根据先验规则认为在一个异常点(组)的最低点之后的2个点内一定会完成恢复到正常水平的陡升过程】，此项不支持修改

DROP_groups = []; % 为原始数据中的各异常点(组)首尾坐标准备一个矩阵
for A = 1 : ceil(length(countdata)./segment_length) % 原始数据分成多个连续窗口寻找其中的异常点(组)
    signal = detrend( countdata( (A-1)*segment_length+1 : A*segment_length) , 0); % 截取当前窗口内的数据为signal，并进行去均值
    diff_signal = [0 ; diff(signal)]; % 计算数据的差分数列，首位添0以匹配窗口长度
    drop_threshold = -1.5*std(diff_signal); % 设置陡降阈值，差分低于它则认为发生了陡降，值取差分数列标准差的1.5倍（由先验测试设置的偏严厉倍数）
    rise_threshold = 1.5*std(diff_signal); % 顺便于此设置陡升阈值，差分高于它则认为发生了陡升，取值对齐陡降阈值

    drop_positions = find(diff_signal < drop_threshold); % 初步找到发生了陡降的点，记录其窗内坐标于drop_positions
    drop_positions = drop_positions(signal(drop_positions) < 0); % 【根据先验规则，将只关注导致了明显偏负的陡降】，故只保留drop_positions中在陡降后值为负的点
    % 【根据先验规则，一个异常点(组)中的陡降(两个点之间的大幅下降)有且仅有1次】，故对于drop_positions中连续的2次或以上陡降，只保留最后一次：
    if ~isempty(drop_positions) % 如果drop_positions非空(即窗口内存在目标陡降行为)
        break_points = [0; find(diff(drop_positions) > 1); length(drop_positions)]; % 找出连续序列的分界点（相邻差值大于1的位置）
        new_drop_positions = arrayfun(@(i) drop_positions(break_points(i+1)), 1:(length(break_points)-1)); % 提取每个连续序列的最后一行
        drop_positions = new_drop_positions(:); % 更新drop_positions并确保列向量格式
    end

    drop_groups = []; % 为窗口数据中的各异常点(组)首尾坐标准备一个矩阵
    i = 1;
    while i <= length(drop_positions) % 遍历剩下的每个陡降点处(考虑到drop_positions可能为空矩阵的情况，不用for循环)
        drop_size = 1; % 为定位到该陡降点(组)的最低点，需检查陡降点后的连续下降情况，先默认陡降点与最低点的合集只有1个点
        while (i + drop_size <= length(drop_positions)) && (diff_signal(drop_positions(i) + drop_size) <= 0) % 在最低点没超出窗口的情况下，如果上述合集的最后一个点仍为降后点
            drop_size = drop_size + 1; % 准备下一次判断
        end
        last_drop = drop_positions(i) + drop_size - 1; % 最终该陡降点(组)的最低点坐标表示为last_drop

        recovery_start = last_drop + 1; % 在陡降点后寻找陡升点，搜寻起点为陡降点(组)最低点的下一个点
        recovery_end = min(last_drop + recovery_window , length(diff_signal)); % 搜寻终点取决于陡升检测窗口大小点数recovery_window，或者直接为窗口内的最后一个点

        if recovery_end >= recovery_start % 正常情况下
            recovery_region = diff_signal(recovery_start:recovery_end); % 陡升搜寻区域的差分数列recovery_region
            has_recovery = any(recovery_region > rise_threshold); % 如果在搜寻区域内有任何差分高于陡升阈值，则判断为陡升行为
        else
            has_recovery = false;
        end

        if has_recovery % 如果在该陡降点处后的搜寻区域内存在陡升行为
            if recovery_region(1) > rise_threshold % 如果搜寻区域的第一个点就陡升
                recovery_size = 1; % 则认为陡升区域仅一个点，因为【根据先验规则，一个异常点(组)中的陡升(两个点之间的大幅上升)同样有且仅有1次】
            else
                recovery_size = 2; % 否则认为陡升区域为2个点，因为陡升确定发生且陡升检测窗口大小点数为2
            end

            % 此时已凑齐一组连续的陡降-陡升行为，故将陡降后的第一个点与陡升前的最后一个点(可能为同一点)的坐标作为一个异常点(组)存入坐标矩阵drop_groups中：
            drop_groups = [drop_groups; drop_positions(i), last_drop + recovery_size - 1];
        end

        i = i + 1;
    end

    DROP_groups = [DROP_groups ; drop_groups + (A-1)*segment_length]; % 获取到该窗的各异常点(组)首尾坐标矩阵drop_groups后，合并排列到总数据的各异常点(组)首尾坐标矩阵DROP_groups
end

% 某些情况下DROP_groups会出现该行指代范围被上一行指代范围完全包含的情况，此时对该行进行删除处理：
j = 2;
while j <= size(DROP_groups, 1)
    if DROP_groups(j, 1) >= DROP_groups(j-1, 1) && DROP_groups(j, 2) <= DROP_groups(j-1, 2) , DROP_groups(j, :) = [];  % 删除当前行
    else , j = j + 1; end
end

% 【根据先验规则，异常点(组)的间隔(以中点为参考)不会低于7个点】，所以对于与前一个陡降点距离在6或以内的陡降点，进行删除处理：
drop_centers = mean(DROP_groups, 2); % 计算每个异常点(组)的中点
keepRows = true(size(drop_centers)); % 初始化需要保留的行索引
for k = 2:length(drop_centers) % 从第二行开始检查
    distance = abs(drop_centers(k) - drop_centers(k-1)); % 计算当前中点与上一个中点的距离
    if distance <= 6 , keepRows(k) = false; end % 如果距离 ≤ 6，标记当前行为需要删除
end
DROP_groups = DROP_groups(keepRows, :); % 保留DROP_groups中符合条件的行
end
%% A2
function filtered_range = FindAbnormalSegment(DROP_groups , countdata)
% 2.异常段识别
% 【根据先验规则，目标异常段由较均匀出现的异常点(组)构成，段长通常在370个点左右，且异常段与异常段之间有数倍于段长的间隔】，故采取DBSCAN聚类算法识别每个由若干异常点(组)构成的异常段
drop_centers = mean(DROP_groups, 2); % 以每个异常点(组)首尾坐标的中间值作为数据参与聚类分析
segment_length = 370; % 单个异常段的期望长度(点个数)
epsilon = segment_length / 4;  % DBSCAN聚类参数一：邻域半径（由先验测试与下值联合设置）
min_pts = 9;                   % DBSCAN聚类参数二：最小点数（由先验测试与上值联合设置）

labels = dbscan(drop_centers, epsilon, min_pts); % 执行DBSCAN聚类，结果数列labels中1~N每种值所在点位置代表drop_centers中对应位置的N种聚类情况，-1值则对应不在聚类中的野值点
clusters_range = []; % 处理聚类结果，为原始数据中的各异常段首尾坐标准备一个矩阵
if ~all(labels == -1) % 如果聚类结果不是仅有野值点
    for cluster_num = 1 : max(labels) % 循环聚类结果的每一簇
        cluster_indices = find(labels == cluster_num); % 找到当前簇的索引值
        cluster_drops = DROP_groups(cluster_indices, :); % 索引值返回到各异常点(组)首尾坐标矩阵DROP_groups，得到当前簇的各异常点(组)首尾坐标矩阵cluster_drops
        all_points = []; % 为当前簇中的各异常段首尾坐标准备一个矩阵
        for m = 1:size(cluster_drops, 1) % 循环当前簇中的每个异常点(组)
            all_points = [all_points; (cluster_drops(m,1):cluster_drops(m,2))']; % 当前簇内的异常点(组)的首尾坐标依次排成一列
        end
        clusters_range = [clusters_range; all_points(1) all_points(end)]; % 取每个簇的第一个异常点(组)的首坐标与最后一个异常点(组)的末坐标，组成各异常段首尾坐标矩阵
    end
    % 对于目前的各异常段位置情况，进一步排查并过滤不符合先验规则的异常段：
    % 过滤条件一：段长
    min_interval = 200;  % 异常段最小允许长度（由先验测试设置）
    max_interval = 600;  % 异常段最大允许长度（由先验测试设置）
    widths = clusters_range(:, 2) - clusters_range(:, 1); % 统计原始数据中每个异常段的长度
    cond1 = (widths >= min_interval) & (widths <= max_interval); % 条件数列(对应异常段长度处在允许范围内)
    filtered_range = clusters_range(cond1, :); % 各异常段首尾坐标矩阵中满足条件数列的对应行组成过滤后的各异常段首尾坐标矩阵filtered_range
    % 过滤条件二：负偏特征
    % 【根据先验规则，异常段在去均值后，其正常点在0值上下正常分布，此外还具有若干相较正常点而言大幅负偏的异常点】，这一特征可通过异常段的归一化幅值的加权和远低于正常段(0附近)来体现
    negativeThreshold = -3; % 用于负偏特征判断的负阈值（由先验测试设置）
    n = 1;
    while n <= size(filtered_range, 1) % 遍历当前的过滤后的各异常段首尾坐标矩阵filtered_range的每行(由于不符合特征的行在当次循环中直接删除，故不使用for循环)
        dataSegment = detrend(countdata(filtered_range(n, 1):filtered_range(n, 2)), 0); % 截取原始数据中当前异常段的数据，并去均值
        dataMax = max(abs(dataSegment)); % 获取用于归一化的分母
        if dataMax > 0
            normalizedData = dataSegment / dataMax; % 归一化
        else , normalizedData = dataSegment;
        end
        weights = abs(normalizedData).^2; % 当前异常段中每个点的二次加权权重，始终为非负值
        weightedSum = sum(normalizedData .* weights); % 该异常段的加权和

        if weightedSum >= negativeThreshold % 加权和高于负阈值则认为该段在0值上下分布均匀，未体现目标负偏特征
            filtered_range(n, :) = [];  % 删除当前行，即后续不处理该段（注意：不递增i，因为删除行后下一行会移到当前位置）
        else
            n = n + 1;  % 只在不删除行时递增i
        end
    end % 循环结束后获得最终的识别完成的原始数据countdata的各异常段首尾坐标矩阵filtered_range
else % 当聚类结果全是野值点时
    filtered_range = [];
end
end
%% A3
function bandpassdata = BandpassLowestEnergy500Hz(countdata)

fs = 24000;  % 采样率

% 取分析数据段
analysisData = countdata;

% 计算功率谱密度
% 使用pwelch方法获得更平滑的频谱估计
nfft = min(4096, length(analysisData));  % FFT点数
[pxx, f] = pwelch(analysisData, hamming(nfft), nfft/2, nfft, fs);

% 定义分析频段
startFreq = 2500; % 根据先验规则，负脉冲影响范围大致就在2500~10000Hz
endFreq = 10000;
bandwidth = 500;

% 创建频段边界矩阵
freqBands = [];
for bandStart = startFreq:bandwidth:endFreq-bandwidth
    bandEnd = bandStart + bandwidth;
    freqBands = [freqBands; bandStart, bandEnd];
end

% 计算各频段能量并找到最低能量频段
minEnergy = inf;
minBandIndex = 1;
bandEnergies = zeros(size(freqBands, 1), 1);

for i = 1:size(freqBands, 1)
    % 找到频率索引
    freqMask = (f >= freqBands(i, 1)) & (f < freqBands(i, 2));

    % 计算频段能量（积分）
    bandEnergy = sum(pxx(freqMask)) * (f(2)-f(1));
    bandEnergies(i) = bandEnergy;

    % 更新最低能量频段
    if bandEnergy < minEnergy
        minEnergy = bandEnergy;
        minBandIndex = i;
    end
end

% 获取最低能量频段的边界
minBand = freqBands(minBandIndex, :);

% 设计带通滤波器
% 使用椭圆滤波器（阶数6，通带波纹0.1dB，阻带衰减40dB）
filterOrder = 6;
passbandRipple = 0.1;  % dB
stopbandAtten = 40;    % dB

% 归一化频率
Wp = minBand/(fs/2);
Ws = [max(minBand(1)-200, 0) min(minBand(2)+200, fs/2)]/(fs/2);

% 设计椭圆滤波器
[n, Wn] = ellipord(Wp, Ws, passbandRipple, stopbandAtten);
if n > 0
    [b, a] = ellip(n, passbandRipple, stopbandAtten, Wp, 'bandpass');
else
    % 如果阶数计算为0，使用默认4阶
    [b, a] = ellip(4, passbandRipple, stopbandAtten, Wp, 'bandpass');
end

% 对analysisData进行滤波
% 使用零相位滤波（filtfilt）
bandpassdata = filtfilt(b, a, analysisData);
end
%% A4
function peakPositions = SlidingEnergyWindow(bandpassdata,countdata)
% 参数设置
windowSize = 370;  % 窗口长度
stepSize = 10;     % 滑动步长

% 取分析数据段
analysisData = bandpassdata;

% 滑动能量窗口计算
numWindows = floor((length(analysisData) - windowSize) / stepSize) + 1;
energyArray = zeros(numWindows, 1);
windowPositions = zeros(numWindows, 1);

for i = 1:numWindows
    startIdx = (i-1) * stepSize + 1;
    endIdx = startIdx + windowSize - 1;
    windowData = analysisData(startIdx:endIdx);
    energyArray(i) = sum(windowData.^2);
    windowPositions(i) = round(startIdx + windowSize/2);
end

% 对能量序列进行去噪处理
% 方法1: Savitzky-Golay滤波（一种用于平滑数据的数学方法，同时保持数据的光滑度和形状）
windowSize = 51; % 窗口大小
polyOrder = 2; % 多项式阶数
energySmoothed = sgolayfilt(log10(log10(energyArray)), polyOrder, windowSize);

% 方法3: 包络提取（使用希尔伯特变换）
analyticSignal = hilbert(energySmoothed);
envelope = abs(analyticSignal);  % 包络线

% 寻找包络线的局部极大值（可疑点）
% 使用更严格的极大值检测，避免噪声干扰
% minPeakDistance = round(windowSize / stepSize / 2);  % 最小峰值距离
minPeakDistance = 200;  % 最小峰值距离
minPeakProminence = 0.01 * max(envelope);  % 最小峰值突出度

% 使用findpeaks函数（需要信号处理工具箱）
[peakEnergies, peakIndices] = findpeaks(envelope, ...
    'MinPeakDistance', minPeakDistance, ...
    'MinPeakProminence', minPeakProminence);

% 如果没有找到峰值，降低要求再找一次
if isempty(peakIndices)
    [peakEnergies, peakIndices] = findpeaks(envelope, ...
        'MinPeakDistance', minPeakDistance/2, ...
        'MinPeakProminence', minPeakProminence/2);
end

% 从原始能量序列中获取对应位置的峰值
% 注意：我们使用去噪后的包络来检测峰值位置，但从原始能量序列获取能量值
if ~isempty(peakIndices)
    peakEnergiesOriginal = energyArray(peakIndices);
    peakPositions = windowPositions(peakIndices);
else
    % 如果仍然没有找到峰值，报错
    error('频判失败，未能找到峰值');
end
end
%% A5
function freqhandrange = FindFreqHandRange(peakPositions,countdata)

% 使用期望周期信息筛选最终的异常段中心点
% 设置周期容差范围
expectedPeriod = 2400;  % 期望的大致周期（采样点数）
periodTolerance = 0.10 * expectedPeriod;  % 允许10%的周期偏差

% 首先确保peakPositions是排序的
peakPositions = sort(peakPositions);

% 计算每个点的前后差分值
numPeaks = length(peakPositions);
isValidPoint = false(numPeaks, 1);  % 标记哪些点被认可

% 对于每个点，检查其与前一个点和后一个点的间隔
for i = 1:numPeaks
    % 获取前向间隔（与前一个点的间隔）
    forwardInterval = Inf;  % 默认为无穷大
    if i > 1
        forwardInterval = peakPositions(i) - peakPositions(i-1);
    end
    
    % 获取后向间隔（与后一个点的间隔）
    backwardInterval = Inf;  % 默认为无穷大
    if i < numPeaks
        backwardInterval = peakPositions(i+1) - peakPositions(i);
    end
    
    % 检查是否至少有一个间隔在期望周期±10%范围内
    forwardValid = (abs(forwardInterval - expectedPeriod) <= periodTolerance);
    backwardValid = (abs(backwardInterval - expectedPeriod) <= periodTolerance);
    
    % 如果至少有一个间隔在容差范围内，则认可该点
    if forwardValid || backwardValid
        isValidPoint(i) = true;
    end
end

% 将所有认可的点组成anomalySamplePositions
anomalySamplePositions = peakPositions(isValidPoint);

% 确保位置按顺序排列
anomalySamplePositions = sort(anomalySamplePositions);

% 从anomalySamplePositions中选择3个代表点
% 参数
expectedPeriod = 2400;  % 期望周期

n = length(anomalySamplePositions);

% 如果点少于3个，直接返回所有点
if n <= 3
    representativePoints = anomalySamplePositions;
    fprintf('点数少于3个，全部作为代表点（异常，不建议采纳）: %s\n', mat2str(representativePoints));
    return;
end

% 初始化
scores = inf(n, 1);  % 每个点的得分，初始化为无穷大
nearestIndices = cell(n, 1);  % 每个点对应的两个最近点的索引

% 对于每个点计算得分
for i = 1:n
    pos_i = anomalySamplePositions(i);
    
    % 存储其他点相对于当前点的偏差
    deviations = zeros(n-1, 1);
    indices = zeros(n-1, 1);
    
    idx = 1;
    for j = 1:n
        if j == i
            continue;
        end
        
        pos_j = anomalySamplePositions(j);
        delta = pos_j - pos_i;
        
        % 计算最近的整数倍
        k = round(delta / expectedPeriod);
        
        % 计算偏差（一小段距离）
        deviation = abs(delta - k * expectedPeriod);
        
        deviations(idx) = deviation;
        indices(idx) = j;
        idx = idx + 1;
    end
    
    % 找到最小的两个偏差
    [sortedDeviations, sortIdx] = sort(deviations);
    
    % 取最小的两个偏差
    if length(sortedDeviations) >= 2
        minTwoDeviations = sortedDeviations(1:2);
        minTwoIndices = indices(sortIdx(1:2));
        
        % 得分是两个最小偏差的和（得分越低越好）
        scores(i) = sum(minTwoDeviations);
        nearestIndices{i} = minTwoIndices;
    else
        % 如果只有1个其他点
        scores(i) = sortedDeviations(1);
        nearestIndices{i} = indices(sortIdx(1));
    end
end

% 找到得分最低的点（最佳点）
[minScore, bestIdx] = min(scores);

% 获取最佳点对应的两个最近点
bestPoint = anomalySamplePositions(bestIdx);

if length(nearestIndices{bestIdx}) >= 2
    secondIdx = nearestIndices{bestIdx}(1);
    thirdIdx = nearestIndices{bestIdx}(2);
    
    secondPoint = anomalySamplePositions(secondIdx);
    thirdPoint = anomalySamplePositions(thirdIdx);
    
    representativePoints = [bestPoint; secondPoint; thirdPoint];
    representativePoints = sort(representativePoints);  % 排序输出
else
    % 如果只有2个点，直接使用所有点
    representativePoints = anomalySamplePositions(1:min(3, n));
end

% 从representativePoints计算偏离距离
expectedPeriod = 2400;  % 期望周期
segmentLength = 600;    % 计划处理段长度
halfSegment = segmentLength / 2;  % 半段长度

% 确保representativePoints是列向量且至少有三个点
representativePoints = representativePoints(:);
if length(representativePoints) < 3
    error('至少需要3个代表点才能计算偏离距离');
end

% 计算每个代表点对2400的余数
remainders = mod(representativePoints, expectedPeriod);

% 计算余数的均值并四舍五入为整数
offset = round(mean(remainders));

N = length(countdata);  % countdata的总长度

% 生成所有中心点位置
centers = offset:expectedPeriod:N;

% 为每个中心点生成处理段及首尾坐标
numSegments = length(centers);
freqhandrange = zeros(numSegments, 2);
for i = 1:numSegments
    center = centers(i);
    
    % 计算段首尾坐标
    startPos = center - halfSegment;
    endPos = center + halfSegment - 1;  % -1 是因为包含起点
    
    % 调整边界
    if startPos < 1
        startPos = 1;
    end
    if endPos > N
        endPos = N;
    end
    
    % 确保段长度至少为1
    if startPos > endPos
        startPos = endPos;
    end
    
    freqhandrange(i, :) = [startPos, endPos];
end
end
%% A6
function freqhandle_locations = FindFinalFreqHandleRange(filtered_range , freqhandrange)
if isempty(filtered_range)
    % 如果 filtered_range 为空，直接返回原始数据
    freqhandle_locations = freqhandrange;
else
    % 否则执行原始的重叠检查逻辑
    keep_rows = true(size(freqhandrange, 1), 1);
    for i = 1:size(freqhandrange, 1)
        start_f = freqhandrange(i, 1);
        end_f = freqhandrange(i, 2);
        overlap_mask = ~(end_f < filtered_range(:, 1) | start_f > filtered_range(:, 2));
        if any(overlap_mask)
            keep_rows(i) = false;
        end
    end
    freqhandle_locations = freqhandrange(keep_rows, :);
end
end
%% A7
function countdata_Elevated = RefindElevateNegativePulsePoint(countdata , filtered_range)

% 7.异常段处理：异常点(组)重新识别与点值拔高
% 在以上识别过程中，为了能准确地聚类，在一开始所使用的陡降与陡升阈值drop/rise_threshold设置得较为严厉，因为此时误判代价大于漏判(基于较精确规则影响下的聚类对于误判十分敏感)；
% 而现在需要处理的异常段已经确定，【根据先验规则，这些异常段的幅值负偏特性相较外界信号偏低】，故能够识别出的异常段基本为非重要数据段，对误判的可接受度较高；
% 由于本负脉冲处理方案为对异常段中的异常点(组)进行点值级别的单独处理，所以采用较为宽松的阈值重新识别原始数据中的异常点(组)以降低漏判，提升整体的负脉冲处理效果。
segment_length = 600;
recovery_window = 2;
DROP_GROUPS = [];
for A = 1 : ceil(length(countdata)./segment_length)
    signal = detrend( countdata( (A-1)*segment_length+1 : A*segment_length) , 0);
    diff_signal = [0 ; diff(signal)];
    drop_threshold = -1*std(diff_signal); % 设置更宽松的陡降阈值，值取差分数列标准差的1倍（由先验测试设置）
    rise_threshold = 1*std(diff_signal); % 同样更宽松的取值，对齐陡降阈值
    drop_positions = find(diff_signal < drop_threshold);
    drop_positions = drop_positions(signal(drop_positions) < 0);
    if ~isempty(drop_positions)
        break_points = [0; find(diff(drop_positions) > 1); length(drop_positions)];
        new_drop_positions = arrayfun(@(i) drop_positions(break_points(i+1)), 1:(length(break_points)-1));
        drop_positions = new_drop_positions(:);
    end
    drop_groups = [];
    i = 1;
    while i <= length(drop_positions)
        drop_size = 1;
        while (i + drop_size <= length(drop_positions)) && (diff_signal(drop_positions(i) + drop_size) <= 0)
            drop_size = drop_size + 1;
        end
        last_drop = drop_positions(i) + drop_size - 1;
        recovery_start = last_drop + 1;
        recovery_end = min(last_drop + recovery_window , length(diff_signal));
        if recovery_end >= recovery_start
            recovery_region = diff_signal(recovery_start:recovery_end);
            has_recovery = any(recovery_region > rise_threshold);
        else , has_recovery = false;
        end
        if has_recovery
            if recovery_region(1) > rise_threshold , recovery_size = 1;
            else , recovery_size = 2; end
            drop_groups = [drop_groups; drop_positions(i), last_drop + recovery_size - 1];
        end
        i = i + 1;
    end
    DROP_GROUPS = [DROP_GROUPS ; drop_groups + (A-1)*segment_length];
end
j = 2;
while j <= size(DROP_GROUPS, 1)
    if DROP_GROUPS(j, 1) >= DROP_GROUPS(j-1, 1) && DROP_GROUPS(j, 2) <= DROP_GROUPS(j-1, 2) , DROP_GROUPS(j, :) = [];
    else , j = j + 1; end
end
% 异常点(组)的重新识别过程相较原先仅进行了2处更改：降低了陡降/陡升阈值的绝对值；删除了关于异常点(组)间隔的条件筛选，宁误判不漏判特殊点

% 点值拔高：【根据先验规则，异常段中异常点(组)构成的连续信号具有与原始信号相仿的低频特征】，所以对异常点(组)附近的值进行针对性地拔高处理。
% 具体方法为：每个异常点(组)中最低点拔高0.9倍距正常低频波形的距离，异常点(组)中其余点以及异常点(组)外最近的一前一后2个点则各自拔高一个与自身值和距正常低频波形距离均有关的数值。
[b, a] = butter(4, 2000/(24000/2), 'low'); % 设置4阶Butterworth低通滤波器，其中截止频率2000Hz(确保能滤掉陡降点(组)的情况下越高越好)，采样率24000Hz,
data_length = length(countdata); % 原始数据长度
countdata_Elevated = countdata; % 先根据原始数据来设置负脉冲处理后的数据countdata_new，在下面的循环中会逐步对其进行修改

for i = 1:size(filtered_range, 1) % 遍历识别到的每个异常段
    seg_start = filtered_range(i, 1); % 当前异常段的起始位置
    seg_end = filtered_range(i, 2);   % 当前异常段的结束位置
    seg_length = seg_end - seg_start + 1; % 当前异常段长度
    extend_length = round(seg_length * 0.2); % 当前异常段的扩展长度(向前后各扩展1/5，以适应正常低频波形的滤波获取)
    base_start = max(1, seg_start - extend_length);       % 分析基底起始点(考虑边界)，一般为异常段的起始点向前延伸扩展长度
    base_end = min(data_length, seg_end + extend_length); % 分析基底结束点(考虑边界)，一般为异常段的结束点向后延伸扩展长度
    base_indices = base_start : base_end; % 分析基底所用数据索引
    base_data = countdata(base_indices); % 分析基底具体数据

    normal_mask = true(length(base_indices), 1); % 为分析基底准备一个正常数据点的标记索引，在下面的循环中会逐步对其进行修改
    relevant_drop_groups = []; % 为位于当前分析基底范围内的异常点(组)准备一个矩阵
    for j = 1:size(DROP_GROUPS, 1) % 遍历所有异常点(组)
        drop_start = DROP_GROUPS(j, 1);
        drop_end = DROP_GROUPS(j, 2);
        if ~(drop_end < base_start || drop_start > base_end)
            relevant_drop_groups = [relevant_drop_groups; drop_start, drop_end]; % 收集位于分析基底内的异常点(组)
        end
    end

    if ~isempty(relevant_drop_groups)
        for k = 1:size(relevant_drop_groups, 1) % 标记分析基底中的这些异常点(组)位置
            drop_start = relevant_drop_groups(k, 1);
            drop_end = relevant_drop_groups(k, 2);
            overlap_start = max(drop_start, base_start); % 计算异常点组在基底索引中的位置
            overlap_end = min(drop_end, base_end);
            rel_start = overlap_start - base_start + 1; % 转换为基底中的相对位置
            rel_end = overlap_end - base_start + 1;
            normal_mask(rel_start:rel_end) = false; % 标记这些位置为异常(false)
        end
    end

    base_normal_values = countdata(base_indices(normal_mask)); % 提取分析基底中的正常数据点
    % 获取正常数据点的100Hz以下低频成分：
    if length(base_normal_values) > 10 % 确保有足够的数据点进行滤波
        % 注意：需要对正常点进行插值以获取连续信号，创建完整基底的插值版本，异常点位置使用NaN
        base_complete = NaN(size(base_data));
        base_complete(normal_mask) = base_normal_values;
        valid_indices = find(~isnan(base_complete)); % 找到非NaN的索引
        valid_values = base_complete(valid_indices); % 非NaN的值
        if length(valid_values) > 10
            interp_indices = 1:length(base_complete); % 创建等间距索引用于滤波
            interp_values = interp1(valid_indices, valid_values, interp_indices, 'linear', 'extrap'); % 对有效值进行插值，填充NaN位置

            base_lowpass = filtfilt(b, a, interp_values); % 应用低通滤波器获取100Hz以下低频成分

            % 找出当前异常段内的需处理点(组)：
            drop_to_fill = [];
            for m = 1:size(DROP_GROUPS, 1)
                drop_start = DROP_GROUPS(m, 1) -1; % 考虑到前后在异常点(组)前后相邻点处大概率已经出现陡降趋势，故将前后相邻点也纳入拔高范围
                drop_end = DROP_GROUPS(m, 2) +1;
                if drop_start >= seg_start-1 && drop_end <= seg_end+1 % 如果异常点(组)在当前异常段范围内(注意不是分析基底范围内)
                    drop_to_fill = [drop_to_fill; drop_start, drop_end]; % 纳入需处理点范围
                end
            end

            % 处理当前异常段内的所有需处理点(组)：
            for n = 1:size(drop_to_fill, 1)
                drop_start = drop_to_fill(n, 1);
                drop_end = drop_to_fill(n, 2);
                drop_indices = drop_start:drop_end; % 获取需处理点(组)的索引
                drop_values = countdata(drop_indices);

                [min_value, min_idx] = min(drop_values); % 找到需处理点(组)中的最低点
                absolute_min_idx = drop_indices(min_idx); % 在整个数据中的绝对索引
                rel_min_idx = absolute_min_idx - base_start + 1; % 计算最低点在分析基底中的相对索引

                if rel_min_idx >= 1 && rel_min_idx <= length(base_lowpass)
                    lowpass_at_min = base_lowpass(rel_min_idx); % 获取最低点位置的低频波形值
                    L = lowpass_at_min - min_value; % 计算当前需处理点(组)最低点的平移距离L(正常低频波形值 - 最低点值)
                    if L > 0 % 确保L为正(需处理点(组)应该比正常数据低)
                        adjustments = zeros(size(drop_values)); % 准备一个数列adjustments用以存放需处理点(组)中每个点需要添加(拔高)的距离
                        for p = 1:length(drop_values)
                            current_idx = drop_indices(p);
                            rel_current_idx = current_idx - base_start + 1;
                            if rel_current_idx >= 1 && rel_current_idx <= length(base_lowpass)
                                lowpass_current = base_lowpass(rel_current_idx); % 获取当前点位置的低频波形值
                                d_current = lowpass_current - drop_values(p); % 计算当前点到低频波形的距离

                                % 根据规则计算调整量
                                if p == min_idx , 
                                    % adjustments(p) = 0.9 * L; %最低点：需拔高0.9倍L (这种方案高频的影响仍明显)
                                    adjustments(p) = L;
                                else
                                    if d_current > 0 , 
                                        % adjustments(p) = 0.9 * d_current * (d_current / L); % 其他点：拔高量按照d_current/L的比例缩放调整量 (这种方案高频的影响仍明显)
                                        adjustments(p) = d_current;
                                    else , adjustments(p) = 0; % 确保调整量不会小于0
                                    end
                                end
                            end
                        end

                        new_drop_values = drop_values + adjustments; % 应用拔高过程

                        % 确保调整后的值不会超过正常低频波形值：
                        for q = 1:length(drop_values)
                            current_idx = drop_indices(q);
                            rel_current_idx = current_idx - base_start + 1;
                            if rel_current_idx >= 1 && rel_current_idx <= length(base_lowpass)
                                lowpass_current = base_lowpass(rel_current_idx);
                                if new_drop_values(q) > lowpass_current
                                    new_drop_values(q) = lowpass_current;
                                end
                            end
                        end
                        countdata_Elevated(drop_indices) = new_drop_values; % 随循环逐步更改获得最终负脉冲处理后的数据countdata_new
                    end
                end
            end
        end
    end
end
end
%% A8
function countdata_handled = FreqSeparate_Shrink_Joint(freqhandle_locations , countdata_Elevated)


%% 初始化参数
% 采样率fs、需进行频域处理的陡降群区域(点单位)freqhandle_locations、原始数据signal
fs = 24000; % 采样率

num_dropouts = size(freqhandle_locations, 1);

% 频带处理参数
freq_range = [1500, 12000]; % 异常响应频段（Hz）
band_width = 500; % 频带分析宽度（Hz）
window_extension = 150; % 窗口扩展点数
filter_order = 100; % 滤波器阶数
context_length = 370; % 前后参考区域长度（固定370个点）

% 创建处理后的信号副本
countdata_handled = countdata_Elevated;

%% 主处理循环：对每个陡降群区域进行处理
for dropout_idx = 1:num_dropouts
    % 获取当前陡降群的原始区域
    start_idx = freqhandle_locations(dropout_idx, 1);
    end_idx = freqhandle_locations(dropout_idx, 2);
    dropout_length = end_idx - start_idx + 1;

    % 扩展窗口以避免边界效应
    ext_start = max(1, start_idx - window_extension);
    ext_end = min(length(countdata_Elevated), end_idx + window_extension);

    % 提取扩展区域信号
    region_signal = countdata_Elevated(ext_start:ext_end);
    region_length = length(region_signal);

    %% 步骤1：分析异常频带的能量分布
    % 计算FFT和功率谱密度
    N = region_length;
    fft_signal = fft(region_signal);
    PSD = abs(fft_signal(1:floor(N/2)+1)).^2 / (fs * N);
    freqs = (0:floor(N/2)) * fs / N;

    % 筛选出目标频段（1500-12000Hz）
    target_idx = freqs >= freq_range(1) & freqs <= freq_range(2);
    target_freqs = freqs(target_idx);
    target_PSD = PSD(target_idx);

    % 将频段划分为多个子带（每个宽度band_width Hz）
    f_low = freq_range(1);
    f_high = freq_range(2);
    num_bands = ceil((f_high - f_low) / band_width);

    freq_bands = zeros(num_bands, 2);
    band_energies = zeros(num_bands, 1);

    % 计算每个子带的能量
    for band_idx = 1:num_bands
        band_start = f_low + (band_idx-1) * band_width;
        band_end = min(f_high, band_start + band_width);

        band_freq_idx = target_freqs >= band_start & target_freqs < band_end;
        freq_bands(band_idx, :) = [band_start, band_end];
        band_energies(band_idx) = sum(target_PSD(band_freq_idx));
    end

    %% 步骤2：根据绝对能量值分类频段
    % 设定阈值：能量值小于threshold的为微小能量频段(注意：如果有部分频判异常段未处理，可尝试增加threshold，但不一定能解决问题)
     % threshold = 20000;%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
     threshold = linspace(2000, 200, length(band_energies));

    % 使用步骤1中计算的band_energies（未归一化的绝对能量值）
    % 直接根据阈值进行分类
    high_energy_idx = band_energies >= threshold';
    low_energy_idx = band_energies < threshold';

    % 获取非微小能量频段（高能量频段）和微小能量频段
    non_trivial_bands = freq_bands(high_energy_idx, :);
    trivial_bands = freq_bands(low_energy_idx, :);

    % 合并相邻或重叠的非微小能量频段
    if ~isempty(non_trivial_bands)
        [~, sort_band_idx] = sort(non_trivial_bands(:, 1));
        non_trivial_bands = non_trivial_bands(sort_band_idx, :);

        merged_bands = non_trivial_bands(1, :);
        for i = 2:size(non_trivial_bands, 1)
            current_band = non_trivial_bands(i, :);
            last_band = merged_bands(end, :);

            if current_band(1) <= last_band(2)
                merged_bands(end, 2) = max(last_band(2), current_band(2));
            else
                merged_bands = [merged_bands; current_band];
            end
        end
        non_trivial_bands = merged_bands;
    end

    %% 步骤3：新滤波方案
    % 确定参考区域（陡降群区域前后各相同长度的区域）
    before_start = max(1, start_idx - context_length);
    before_end = start_idx - 1;

    after_start = end_idx + 1;
    after_end = min(length(countdata_Elevated), end_idx + context_length);

    % 提取参考区域信号
    before_signal = countdata_Elevated(before_start:before_end);
    after_signal = countdata_Elevated(after_start:after_end);

    % 如果有哪一边的参考区域长度不够，则只参考另一边
    if length(before_signal) < context_length
        before_signal = after_signal;
    end
    if length(after_signal) < context_length
        after_signal = before_signal;
    end

    % 提取陡降群区域扩展后的原始信号
    dropout_signal = countdata_Elevated(ext_start:ext_end);

    % 初始化重建信号
    reconstructed_signal = zeros(size(dropout_signal));

    %% 3.1 保留1500Hz以下频段的原始波形
    % 设计低通滤波器（截止频率1500Hz）
    f_cutoff_norm = 1500 / (fs/2);
    if f_cutoff_norm < 1
        b_low = fir1(filter_order, f_cutoff_norm, 'low');
        low_freq_component = filtfilt(b_low, 1, dropout_signal);
        reconstructed_signal = reconstructed_signal + low_freq_component;
    else
        reconstructed_signal = reconstructed_signal + dropout_signal;
    end

    %% 3.2 处理非微小能量频段：直接保留原始波形中的这些频段
    for band_idx = 1:size(non_trivial_bands, 1)
        band = non_trivial_bands(band_idx, :);

        % 归一化截止频率
        f_low_norm = band(1) / (fs/2);
        f_high_norm = band(2) / (fs/2);

        % 根据频段与奈奎斯特频率的关系选择滤波器类型
        if f_high_norm < 1
            % 频段完全在奈奎斯特频率以下：使用带通滤波器
            b_band = fir1(filter_order, [f_low_norm, f_high_norm], 'bandpass');
        elseif f_low_norm < 1
            % 频段上限达到或超过奈奎斯特频率：使用高通滤波器
            b_band = fir1(filter_order, f_low_norm, 'high');
        end

        % 提取该频段的波形
        band_component = filtfilt(b_band, 1, dropout_signal);

        % 直接保留，不调整能量
        reconstructed_signal = reconstructed_signal + band_component;
    end

    %% 3.3 处理微小能量频段：调整能量至前后参考区域平均能量
    ENERGY_RATIO = [];
    for band_idx = 1:size(trivial_bands, 1)
        band = trivial_bands(band_idx, :);

        % 归一化截止频率
        f_low_norm = band(1) / (fs/2);
        f_high_norm = band(2) / (fs/2);

        % 根据频段与奈奎斯特频率的关系选择滤波器类型
        if f_high_norm < 1
            % 频段完全在奈奎斯特频率以下：使用带通滤波器
            b_band = fir1(filter_order, [f_low_norm, f_high_norm], 'bandpass');
        elseif f_low_norm < 1
            % 频段上限达到或超过奈奎斯特频率：使用高通滤波器
            b_band = fir1(filter_order, f_low_norm, 'high');
        end

        % 提取三个区域的该频段波形
        dropout_band = filtfilt(b_band, 1, dropout_signal);
        before_band = filtfilt(b_band, 1, before_signal);
        after_band = filtfilt(b_band, 1, after_signal);

        % 计算能量（使用陡降群长度对应的部分）
        region_offset = start_idx - ext_start;
        dropout_band_original = dropout_band(...
            region_offset+1:region_offset+dropout_length);

        % 计算参考区域中长度的能量
        before_energy = median(before_band.^2);
        after_energy = median(after_band.^2);

        % 计算目标能量（前后参考区域能量的平均值）
        target_energy = (before_energy + after_energy) / 2;
        % target_energy = min(before_energy , after_energy);

        % 计算当前能量
        current_energy = median(dropout_band_original.^2);

        % 计算调整系数
        if current_energy > 0
            energy_ratio = sqrt(target_energy / current_energy);
        else
            energy_ratio = 0;
        end

        if energy_ratio > 1
            energy_ratio = 1;
        end

        % 调整能量：对整个扩展区域的该频段波形应用系数
        adjusted_band = dropout_band * energy_ratio;

        ENERGY_RATIO = [ENERGY_RATIO;energy_ratio];

        % 累加到重建信号
        reconstructed_signal = reconstructed_signal + adjusted_band;
    end

    %% 步骤4：替换原始区域
    % 计算原始区域的相对位置
    region_offset = start_idx - ext_start;
    original_region_length = dropout_length;

    % 提取重建信号中的对应部分
    replacement_signal = reconstructed_signal(...
        region_offset+1:region_offset+original_region_length);

    % 替换原始信号中的陡降群区域
    countdata_handled(start_idx:end_idx) = replacement_signal;
end
end