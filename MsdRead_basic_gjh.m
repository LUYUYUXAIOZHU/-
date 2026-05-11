function [acc,info] = MsdRead_basic_gjh(filename)

%%  打开msd文件句柄
fid = fopen(filename);
HEAD = fread(fid,1,'ushort'); 
sec = 1;
while ~isempty(HEAD)
info.Basic.Head     = HEAD;

dump = fread(fid,2,'uint');
info.LineNumber     = dump(1);
info.PointNumber    = dump(2);

dump = fread(fid,1,'ushort');
info.ChlNumber      = dump;

dump = fread(fid,3,'float');
info.GeoLoc.X(sec)     = dump(1);
info.GeoLoc.Y(sec)     = dump(2);
info.GeoLoc.H(sec)     = dump(3);

% dump = fread(fid,1,'ulong');
dump = fread(fid,1,'ubit64');
info.Time.Samptick(sec)  = dump;

dump = fread(fid,1,'ushort');
info.Samprate(sec)  = dump;

dump = fread(fid,4,'uchar');
info.Basic.Filever  = dump(2);
info.Basic.ChlNumber= dump(3);

dump = fread(fid,1,'ushort');  % Preserved

dump = fread(fid,3,'float');
info.GeoLoc.Lat(sec)     = dump(1);
info.GeoLoc.Lon(sec)     = dump(2);
info.GeoLoc.Alt(sec)     = dump(3);

dump = fread(fid,1,'ubit64');  % Preserved

dump = fread(fid,1,'ubit32');  % Preserved


data = fread(fid,9*info.Samprate(sec) ,'ubit8');
numOfIntegers = floor(length(data) / 3);

for i = 1:numOfIntegers
    % 取出三个字节
    adc_h = data(3*i - 2);
    adc_m = data(3*i - 1);
    adc_l = data(3*i);
    
    % 拼接成24位整数
    count = uint32(adc_h) * 2^16 + uint32(adc_m) * 2^8 + uint32(adc_l);
    int24Array(i) = count;
    
    % 处理有符号整数
    if bitget(count, 24) == 1
        % 负数 (2's complement)
        count_signed = double(count) - 2^24;
    else
        % 正数
        count_signed = double(count);
    end
    int24SignedArray(i) = count_signed;
end

ac(:,:,sec) = reshape(int24SignedArray,3,[]);

sec = sec + 1;
HEAD = fread(fid,1,'ushort');

end

acc = reshape(ac,3,[]);
acc = acc'.*0.000298/1000/25;

end