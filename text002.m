%% segment_preprocess_demo.m
% 超长音频分段处理 + 预处理示例
% 依赖模块：
% load_audio.m
% dc_normalize.m
% filter_preemphasis.m

clc; clear;

%% 1. 音频文件路径
filePath = '"D:\Downloads\xwechat_files\wxid_abl9yxtb3e4422_a125\msg\file\2026-04\matlab_homework\MATLAB作业\AudioPreprocessingMATLAB\hlupk-h4ayt.wav"';  % 替换为你的音频文件名
audioObj = load_audio(filePath);   % 读取音频和元信息
fs = audioObj.fs;
numSamples = length(audioObj.rawData);
duration = audioObj.duration;

fprintf('Audio duration: %.2f s, Sample rate: %d Hz\n', duration, fs);

%% 2. 分段参数
segSec = 10;                     % 每段长度（秒）
segSamples = segSec * fs;        % 每段采样数
numSegs = ceil(numSamples / segSamples);

% 预处理配置
cfg.normalizeMode = 'peak';
cfg.filterMode = 'highpass';
cfg.hpCutoff = 80;
cfg.preEmphasis = true;
cfg.preEmphasisAlpha = 0.97;

%% 3. 循环分段处理
processedSegments = cell(1, numSegs);
plotData = cell(1, numSegs);  % 缩略波形数据

for i = 1:numSegs
    startSample = (i-1)*segSamples + 1;
    endSample = min(i*segSamples, numSamples);
    
    % 分段读取音频
    x = audioObj.rawData(startSample:endSample);
    
    % 预处理
    x = dc_normalize(x, cfg.normalizeMode);
    x = filter_preemphasis(x, fs, cfg);
    
    % 保存处理结果
    processedSegments{i} = x;
    
    % 生成缩略波形数据（min/max）
    pixelWidth = 500;  % GUI 显示宽度
    N = length(x);
    factor = max(floor(N / pixelWidth),1);
    x_plot = zeros(2, ceil(N/factor));
    for j = 1:size(x_plot,2)
        idx = (j-1)*factor + (1:factor);
        idx(idx>N) = [];
        x_plot(1,j) = min(x(idx));
        x_plot(2,j) = max(x(idx));
    end
    t_plot = linspace((startSample-1)/fs, endSample/fs, size(x_plot,2));
    plotData{i}.x_plot = x_plot;
    plotData{i}.t_plot = t_plot;
    
    fprintf('Processed segment %d/%d (%.2f s - %.2f s)\n', ...
        i, numSegs, (startSample-1)/fs, endSample/fs);
end

%% 4. 绘制示例：第一段缩略波形
figure('Name','First Segment Display','NumberTitle','off');
plot(plotData{1}.t_plot, plotData{1}.x_plot);
xlabel('Time (s)');
ylabel('Amplitude');
title('First Segment Display Waveform (min/max)');

%% 5. 连用方式
% 假设你之前的 preprocess_audio 主函数用于整段处理
% 这里可以对每段音频单独调用 preprocess_audio 替代 dc_normalize + filter_preemphasis
% 示例：
% cfg.targetFs = 16000;
% cfg.channelMode = 'mean';
% for i = 1:numSegs
%     audioSegmentObj.rawData = audioObj.rawData((i-1)*segSamples+1:min(i*segSamples,numSamples));
%     audioSegmentObj.fs = fs;
%     processedSegments{i} = preprocess_audio(audioSegmentObj, cfg).procData;
% end