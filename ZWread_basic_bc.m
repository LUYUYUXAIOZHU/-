%%  读数据代码使用方法：
%  在命令行窗口输入以下2行内容：
%  cd("F:\MATLAB R2022A\matlab程序杂物间"); % ← 此处填该.m代码文件所在路径
%  tic;[CountData,SystemParameter,EnvironmentMonitor,Angle_3D,Location] = ZWread_basic_bc('E:\ZW_H1003_00_20250508011500.zw');toc; % ← 此处填需要读的.ZW文件所在路径
%  回车即可，读取完整的5min数据大概需要40s，完成后5项结果位于工作区，其中QuakeData为X、Y、Z三个分量的振动数据Count值(等比于加速度)，3D角度和经纬高程是每0.1s记录一次

function [QuakeData,SystemParameter,EnvironmentMonitor,Angle_3D,Location] = ZWread_basic_bc(filename)
% 高频冰声检波器ZW文件解析代码
konofile = fopen(filename); % 打开目标ZW文件
file_m_type = {'bit8','bit16','bit24','bit32'}; % 动态位宽索引

dowob = fread(konofile,3,'ushort');
SystemParameter(1).SystemParameter        = '文件头';           SystemParameter(1).value = dowob(1);      SystemParameter(1).unit = [];              SystemParameter(1).note = [];
SystemParameter(11).SystemParameter       = '采样率';           SystemParameter(11).value = dowob(2);     SystemParameter(11).unit = 'Hz';           SystemParameter(11).note = [];
SystemParameter(2).SystemParameter        = '仪器识别号';       SystemParameter(2).value = dowob(3);      SystemParameter(2).unit = [];              SystemParameter(2).note = [];

dowob = fread(konofile,1,'uchar'); % 预留，读掉

dowob = fread(konofile,1,'uchar');
EnvironmentMonitor(17).EnvironmentMonitor = '4G信号强度';       EnvironmentMonitor(17).value = dowob(1);   EnvironmentMonitor(17).unit = [];          EnvironmentMonitor(17).note = '最大值31  99=启动中';    

dowob = fread(konofile,3,'float32');
EnvironmentMonitor(1).EnvironmentMonitor  = '经度';             EnvironmentMonitor(1).value = dowob(1);    EnvironmentMonitor(1).unit = [];           EnvironmentMonitor(1).note = [];    
EnvironmentMonitor(2).EnvironmentMonitor  = '纬度';             EnvironmentMonitor(2).value = dowob(2);    EnvironmentMonitor(2).unit = [];           EnvironmentMonitor(2).note = [];    
EnvironmentMonitor(3).EnvironmentMonitor  = '高程';             EnvironmentMonitor(3).value = dowob(3);    EnvironmentMonitor(3).unit = [];           EnvironmentMonitor(3).note = [];    

dowob = fread(konofile,1,'uchar');
SystemParameter(3).SystemParameter        = '协议版本识别号';    SystemParameter(3).value = dowob(1);       SystemParameter(3).unit = [];              SystemParameter(3).note = '4=地震仪压缩版本  5=A1加速度版本  100=高采样率加速度压缩版本';

dowob = fread(konofile,3,'uchar');
SystemParameter(24).SystemParameter       = '雨量传感器状态';    SystemParameter(24).value = dowob(1);      SystemParameter(24).unit = [];             SystemParameter(24).note = '0=正常  非0=异常';
SystemParameter(25).SystemParameter       = '气象传感器状态';    SystemParameter(25).value = dowob(2);      SystemParameter(25).unit = [];             SystemParameter(25).note = '0=正常  非0=异常';
SystemParameter(26).SystemParameter       = '土壤传感器状态';    SystemParameter(26).value = dowob(3);      SystemParameter(26).unit = [];             SystemParameter(26).note = '0=正常  非0=异常';

dowob = fread(konofile,1,'float32');
EnvironmentMonitor(9).EnvironmentMonitor  = '空气压强';         EnvironmentMonitor(9).value = dowob(1);     EnvironmentMonitor(9).unit = 'kPa';        EnvironmentMonitor(9).note = [];    

dowob = fread(konofile,1,'uint32');
EnvironmentMonitor(14).EnvironmentMonitor = '光照强度';         EnvironmentMonitor(14).value = dowob(1);    EnvironmentMonitor(14).unit = [];          EnvironmentMonitor(14).note = [];    

dowob = fread(konofile,6,'float32');
EnvironmentMonitor(16).EnvironmentMonitor = '降雨量';           EnvironmentMonitor(16).value = dowob(1);     EnvironmentMonitor(16).unit = [];          EnvironmentMonitor(16).note = [];    
EnvironmentMonitor(7).EnvironmentMonitor  = '空气温度';         EnvironmentMonitor(7).value = dowob(2);      EnvironmentMonitor(7).unit = [];           EnvironmentMonitor(7).note = [];    
EnvironmentMonitor(8).EnvironmentMonitor  = '空气湿度';         EnvironmentMonitor(8).value = dowob(3);      EnvironmentMonitor(8).unit = [];           EnvironmentMonitor(8).note = [];    
EnvironmentMonitor(10).EnvironmentMonitor = '土壤温度';         EnvironmentMonitor(10).value = dowob(4);     EnvironmentMonitor(10).unit = [];          EnvironmentMonitor(10).note = [];    
EnvironmentMonitor(11).EnvironmentMonitor = '土壤湿度';         EnvironmentMonitor(11).value = dowob(5);     EnvironmentMonitor(11).unit = [];          EnvironmentMonitor(11).note = [];    
EnvironmentMonitor(15).EnvironmentMonitor = '太阳能电压';       EnvironmentMonitor(15).value = dowob(6);     EnvironmentMonitor(15).unit = 'V';         EnvironmentMonitor(15).note = [];    

dowob = fread(konofile,1,'float32');
SystemParameter(14).SystemParameter       = '仪器内部供电电压';  SystemParameter(14).value = dowob(1);        SystemParameter(14).unit ='V';             SystemParameter(14).note = [];

dowob = fread(konofile,1,'float32');
EnvironmentMonitor(13).EnvironmentMonitor = '地下水位';         EnvironmentMonitor(13).value = dowob(1);     EnvironmentMonitor(13).unit ='m';          EnvironmentMonitor(13).note = [];

dowob = fread(konofile,1,'short');
SystemParameter(20).SystemParameter       = '智能电源温度';      SystemParameter(20).value = dowob(1)./10;    SystemParameter(20).unit ='°';             SystemParameter(20).note = [];

dowob = fread(konofile,1,'ushort');
SystemParameter(21).SystemParameter       = '智能电源电池电压';  SystemParameter(21).value = dowob(1)./10;    SystemParameter(21).unit = 'V';             SystemParameter(21).note = [];

dowob = fread(konofile,2,'float32');
SystemParameter(22).SystemParameter       = '智能电源充电电流';  SystemParameter(22).value = dowob(1);        SystemParameter(22).unit = 'A';             SystemParameter(22).note = [];
SystemParameter(23).SystemParameter       = '智能电源放电电流';  SystemParameter(23).value = dowob(2);        SystemParameter(23).unit = 'A';             SystemParameter(23).note = [];

dowob = fread(konofile,3,'float32');
SystemParameter(16).SystemParameter       = '速度传感器周期';    SystemParameter(16).value = dowob(1);        SystemParameter(16).unit = [];              SystemParameter(16).note = [];
SystemParameter(17).SystemParameter       = '速度传感器阻尼';    SystemParameter(17).value = dowob(2);        SystemParameter(17).unit = [];              SystemParameter(17).note = [];
SystemParameter(18).SystemParameter       = '速度传感器灵敏度';  SystemParameter(18).value = dowob(3);        SystemParameter(18).unit = 'μm/s/count';    SystemParameter(18).note = [];

dowob = fread(konofile,1,'float32');
SystemParameter(13).SystemParameter       = '加速度传感器灵敏度'; SystemParameter(13).value = dowob(1);        SystemParameter(13).unit = 'cm/s^2/count';  SystemParameter(13).note = [];

dowob = fread(konofile,1,'ushort');
EnvironmentMonitor(12).EnvironmentMonitor = '风速';             EnvironmentMonitor(12).value = dowob(1)./10;  EnvironmentMonitor(12).unit = 'm/s';        EnvironmentMonitor(12).note = [];    

dowob = fread(konofile,2,'uchar');
EnvironmentMonitor(13).EnvironmentMonitor = '风向';             EnvironmentMonitor(13).value = dowob(1);      EnvironmentMonitor(13).unit = [];           EnvironmentMonitor(13).note = [];    
SystemParameter(27).SystemParameter       = '风传感器状态';      SystemParameter(27).value = dowob(2);         SystemParameter(27).unit = [];              SystemParameter(27).note = [];

dowob = fread(konofile,1,'uchar');
SystemParameter(19).SystemParameter       = '智能电源状态';      SystemParameter(19).value = dowob(1);         SystemParameter(19).unit = [];              SystemParameter(19).note = '0=接入  非0=未接入';

dowob = fread(konofile,1,'char');
SystemParameter(4).SystemParameter        = '时区';             SystemParameter(4).value = dowob(1);          SystemParameter(4).unit = [];               SystemParameter(4).note = '8=北京时间';

dowob = fread(konofile,1,'uchar');
SystemParameter(12).SystemParameter       = '震动数据类型';      SystemParameter(12).value = dowob(1);         SystemParameter(12).unit = [];              SystemParameter(12).note = '0或1=速度+加速度数据  2=速度数据  3=UVW数据  4=加速度数据';

dowob = fread(konofile,1,'uchar');
SystemParameter(28).SystemParameter       = '水位传感器状态';    SystemParameter(28).value = dowob(1);         SystemParameter(28).unit = [];              SystemParameter(28).note = '0=正常  非0=异常';

dowob = fread(konofile,1,'ushort');
SystemParameter(5).SystemParameter        = '年';               SystemParameter(5).value = dowob(1);          SystemParameter(5).unit = [];               SystemParameter(5).note = [];

dowob = fread(konofile,6,'uchar');
SystemParameter(6).SystemParameter        = '月';               SystemParameter(6).value = dowob(1);          SystemParameter(6).unit = [];               SystemParameter(6).note = [];
SystemParameter(7).SystemParameter        = '日';               SystemParameter(7).value = dowob(2);          SystemParameter(7).unit = [];               SystemParameter(7).note = [];
SystemParameter(8).SystemParameter        = '时';               SystemParameter(8).value = dowob(3);          SystemParameter(8).unit = [];               SystemParameter(8).note = [];
SystemParameter(9).SystemParameter        = '分';               SystemParameter(9).value = dowob(4);          SystemParameter(9).unit = [];               SystemParameter(9).note = [];
SystemParameter(10).SystemParameter       = '秒';               SystemParameter(10).value = dowob(5);         SystemParameter(10).unit = [];              SystemParameter(10).note = [];
SystemParameter(15).SystemParameter       = '剩余存储量';        SystemParameter(15).value = dowob(6);         SystemParameter(15).unit = '%';             SystemParameter(15).note = [];

batterypercent = BATTERY(SystemParameter(14).value);   SystemParameter(14).note = ['电池百分比电量：',num2str(batterypercent),'% （注：损耗渐积误差，百分比仅作参考）'];

BasePoint = fread(konofile,3,'bit32')';                             % 基准样点

% 以上为5min一个的文件头部内容，以下为0.1s一个的ZW子块内容，最终输出震动数据、三维角度、经纬高度

sec = 0.1;  sec_record = [];                                        % 0.1秒一个块

if      SystemParameter(12).value == 0,         ChannelNumber = 6;  % 关于震动数据类型，如果是同时存速度+加速度数据则是6通道
elseif  SystemParameter(12).value == 1,         ChannelNumber = 6;
else,                                           ChannelNumber = 3;  % 只存速度或加速度数据则是3通道
end

Angle_3D = [];  Location = [];  QuakeData = [];  TIMESTAMP = [];
TimeStamp = fread(konofile,1,'uint32');                             % 时间戳
while (~isempty(TimeStamp))                                                                         % 只要上一个循环最后还能读出下个0.1秒的时间戳，就继续循环
    dowob = fread(konofile,3,'float32');
        RollAngle  = dowob(1);                                                                      % 横滚角
        PitchAngle = dowob(2);                                                                      % 俯仰角
        YawAngle   = dowob(3);                                                                      % 偏航角
    Angle_3D = [Angle_3D ; RollAngle PitchAngle YawAngle];                                          % 排列每0.1秒的3维角度
    
    dowob = fread(konofile,3,'bit32');
        BaseAccelerationX = dowob(1);                                                               % X分量基准加速度
        BaseAccelerationY = dowob(2);                                                               % Y分量基准加速度
        BaseAccelerationZ = dowob(3);                                                               % Z分量基准加速度
    
    dowob = fread(konofile,3,'float32');
        Longitude = dowob(1);                                                                       % 经度
        Latitude  = dowob(2);                                                                       % 纬度
        Elevation = dowob(3);                                                                       % 高程
    Location = [Location ; Longitude Latitude Elevation];                                           % 排列每0.1秒的经度纬度高程
    
    dowob = fread(konofile,24,'uint8');                                                             % 预留了24个bit，读掉
    
    bitwidth = fread(konofile,1,'uint8');                                                           % 占用位宽说明位
    
    dowob = fread(konofile,ChannelNumber*0.1*SystemParameter(11).value,file_m_type{bitwidth/8});    % 连读所有通道0.1s的震动数据
        deltadata = (reshape(dowob,ChannelNumber,[]))';                                             % 把0.1秒的xyzxyzxyz...数据整理成三行再转置，注意每个数是前一个数的变动值
        data      = [BaseAccelerationX BaseAccelerationY BaseAccelerationZ] + cumsum(deltadata);    % 基准值+变动值=实际值
    QuakeData = [QuakeData ; data];                                                                 % 排列每0.1秒的震动数据
    
    sec_record = [sec_record;sec];  sec = sec + 0.1;

    TimeStamp = fread(konofile,1,'uint32');                                                         % 再读下一个0.1s的时间戳，在下一个循环开始时用于判断
    TIMESTAMP = [TIMESTAMP;TimeStamp];                                                              % 用于检测是否有时间戳倒退或跳跃问题
end

% 给文件头部内容补充子块记录的连续三维角和经纬高度信息，方便以每5min一次分析长时间的连续变化
EnvironmentMonitor(4).EnvironmentMonitor = '横滚角';  EnvironmentMonitor(4).value = Angle_3D(1,1);  EnvironmentMonitor(4).unit = '°';  EnvironmentMonitor(4).note = [];
EnvironmentMonitor(5).EnvironmentMonitor = '俯仰角';  EnvironmentMonitor(5).value = Angle_3D(1,2);  EnvironmentMonitor(5).unit = '°';  EnvironmentMonitor(5).note = [];
EnvironmentMonitor(6).EnvironmentMonitor = '偏航角';  EnvironmentMonitor(6).value = Angle_3D(1,3);  EnvironmentMonitor(6).unit = '°';  EnvironmentMonitor(6).note = [];
EnvironmentMonitor(1).value = Location(1,1);                        % 前面有读写经纬高度的struct位置，这里只需赋个值
EnvironmentMonitor(2).value = Location(1,2);
EnvironmentMonitor(3).value = Location(1,3);

% 给文件头部内容补充存储数值的物理意义
SystemParameter(30).SystemParameter = '存储数值物理意义'; 
    SystemParameter(30).value = '带有基准值的Count值'; SystemParameter(30).unit = '每个有效Count值代表300纳伏电压'; SystemParameter(30).note = '将数值先去除基准值【detrend(,0)】，再×300×10^(-9)即为电压值V';


% 给文件头部内容补充该5min文件的判断时间戳异常信息，当新对时卫星时间时，可能会导致数据文件比300秒多或者少
SystemParameter(31).SystemParameter = '该文件时间戳异常判断'; 
if ~all(ismember(diff(TIMESTAMP),1))                                % 如果时间戳监测序列中间有间隔不为1，则发生了新对时，数据就不是5min整
    SystemParameter(31).value = '异常'; SystemParameter(31).unit = []; SystemParameter(31).note = '可能发生了重新对时，数据不是5分钟整';
else 
    SystemParameter(31).value = '无异常'; SystemParameter(31).unit = []; SystemParameter(31).note = [];
end

fclose(konofile);                                                   % 关闭fopen命令打开的文件

function [batterypercent] = BATTERY(X) % 注意，index会随电池损耗而不再适用，建议每次完整耗电过程都进行更新
index = [
100	95	90	85	80	75	70	65	60	55	50	45	40	35	30	25	20	15	10	5	0
12.4260078440674	12.2793396001793	12.1405702167074	11.9798432469722	11.8408563348994	11.7256112896745	11.6070843526883	11.4884722225337	11.3582013274328	11.1961708510491	11.0389128076047	10.9456072493213	10.8665356728659	10.7969816634731	10.7207676865549	10.6225331394499	10.4830947629245	10.2948638163253	10.0877823981814	9.97020584916218	8.40612752772872
];
batterypercent = 0; % 若后续循环未能成功赋值，此行保证函数不报错
for i = 1 : 21
    if X >= index(2,i)
        batterypercent = index(1,i);
        break
    end
end
end
end