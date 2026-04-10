%% AudioPreprocessingDemo_Full.m
% 完整示例脚本：整段 + 分段 + 缩略波形
function text003
%clc; clear; close all;
    

%% 1. 读取音频
filePath = 'D:\Downloads\xwechat_files\wxid_abl9yxtb3e4422_a125\msg\file\2026-04\matlab_homework\MATLAB作业\AudioPreprocessingMATLAB\hlupk-h4ayt.wav';  % 替换成你的音频文件
audioObj = load_audio(filePath);

fprintf('Audio info:\n');
fprintf('Sampling rate: %d Hz\n', audioObj.fs);
fprintf('Channels: %d\n', audioObj.numChannels);
fprintf('Duration: %.2f s\n', audioObj.duration);

%% 2. 配置预处理参数
cfg.targetFs = 16000;         
cfg.channelMode = 'mean';     
cfg.normalizeMode = 'peak';   
cfg.filterMode = 'highpass';  
cfg.hpCutoff = 80;            
cfg.bpRange = [300 3400];     
cfg.preEmphasis = true;       
cfg.preEmphasisAlpha = 0.97;  

%% 3. 预处理整段音频
procObj = preprocess_audio(audioObj, cfg);
x = procObj.procData;
fs_proc = procObj.procFs;

% 图1：整段处理波形
t_full = (0:length(x)-1)/fs_proc;
figure('Name','Processed Audio Waveform','NumberTitle','off');
plot(t_full, x);
xlabel('Time (s)'); ylabel('Amplitude');
title('Processed Audio Waveform');

%% 4. 分段读取示例（5~10s）
tStart = 5; tEnd = 10;
seg = get_audio_segment(audioObj, tStart, tEnd);

% 图2：原始片段波形
figure('Name','Segment Waveform','NumberTitle','off');
plot((0:length(seg)-1)/audioObj.fs, seg);
xlabel('Time (s)'); ylabel('Amplitude');
title(sprintf('Segment: %.1f s - %.1f s', tStart, tEnd));

% 图3：缩略显示片段（模拟 GUI 波形缩放，500 像素宽）
[x_plot, t_plot] = get_display_wave(audioObj, tStart, tEnd, 500);
figure('Name','Segment Display Waveform','NumberTitle','off');
plot(t_plot, x_plot);
xlabel('Time (s)'); ylabel('Amplitude');
title('Segment Display Waveform (min/max)');

%% 5. 分段处理 + 缩略显示（First Segment GUI 风格）
% 示例：前 10 秒分段
segSamples = 10*audioObj.fs;
firstSegmentObj = audioObj;
firstSegmentObj.rawData = audioObj.rawData(1:segSamples);
procSeg = preprocess_audio(firstSegmentObj, cfg);

% 缩略显示
pixelWidth = 500;
N = length(procSeg.procData);
factor = max(floor(N/pixelWidth),1);
x_plot2 = zeros(2, ceil(N/factor));
for j = 1:size(x_plot2,2)
    idx = (j-1)*factor + (1:factor); idx(idx>N) = [];
    x_plot2(1,j) = min(procSeg.procData(idx));
    x_plot2(2,j) = max(procSeg.procData(idx));
end
t_plot2 = linspace(0, 10, size(x_plot2,2));

% 图4：第一段缩略波形
figure('Name','First Segment Display Waveform (min/max)','NumberTitle','off');
plot(t_plot2, x_plot2);
xlabel('Time (s)'); ylabel('Amplitude');
title('First Segment Display Waveform (min/max)');

%% 6. 播放处理后的整段音频
disp('Playing processed audio...');
player = audioplayer(x, fs_proc);
playblocking(player);

end
        