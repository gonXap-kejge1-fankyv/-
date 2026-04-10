%% AudioPreprocessingDemo.m
% 完整示例脚本：加载、预处理、分段绘图、查看波形
% 依赖模块：
% load_audio.m
% channel_resample.m
% dc_normalize.m
% filter_preemphasis.m
% preprocess_audio.m
% get_audio_segment.m

%% 1. 读取音频
filePath = 'D:\Downloads\xwechat_files\wxid_abl9yxtb3e4422_a125\msg\file\2026-04\matlab_homework\MATLAB作业\AudioPreprocessingMATLAB\hlupk-h4ayt.wav.';  % 替换成你的音频文件名
audioObj = load_audio(filePath);

fprintf('Audio info:\n');
fprintf('Sampling rate: %d Hz\n', audioObj.fs);
fprintf('Channels: %d\n', audioObj.numChannels);
fprintf('Duration: %.2f s\n', audioObj.duration);

%% 2. 配置预处理参数
cfg.targetFs = 16000;         % 目标采样率
cfg.channelMode = 'mean';      % 'left' / 'right' / 'mean'
cfg.normalizeMode = 'peak';    % 'peak' / 'rms' / 'none'
cfg.filterMode = 'highpass';   % 'none' / 'highpass' / 'bandpass'
cfg.hpCutoff = 80;             % 高通滤波截止频率
cfg.bpRange = [300 3400];      % 带通范围（可选）
cfg.preEmphasis = true;        % 是否做预加重
cfg.preEmphasisAlpha = 0.97;   % 预加重系数

%% 3. 预处理音频
procObj = preprocess_audio(audioObj, cfg);

x = procObj.procData;
fs_proc = procObj.procFs;

%% 绘制整体波形
t = (0:length(x)-1)/fs_proc;
figure('Name','Processed Audio Waveform','NumberTitle','off');
plot(t, x);
xlabel('Time (s)');
ylabel('Amplitude');
title('Processed Audio Waveform');

%% 播放处理后的音频
disp('Playing processed audio...');
player = audioplayer(x, fs_proc);
playblocking(player);

%% 4. 分段读取和波形显示（适合长音频）
% 取音频 5~10 秒段
tStart = 5;
tEnd = 10;

seg = get_audio_segment(audioObj, tStart, tEnd);

% 绘制原始片段波形
figure('Name','Segment Waveform','NumberTitle','off');
plot((0:length(seg)-1)/audioObj.fs, seg);
xlabel('Time (s)');
ylabel('Amplitude');
title(sprintf('Segment: %.1f s - %.1f s', tStart, tEnd));

% 绘制缩略显示（模拟 GUI 波形缩放，500 像素宽）
addpath('C:\Users\Lenovo\Desktop\MATLAB作业\AudioPreprocessingMATLAB');
[x_plot, t_plot] = get_display_wave(audioObj, tStart, tEnd, 500);
figure('Name','Segment Display Waveform','NumberTitle','off');
plot(t_plot, x_plot);
xlabel('Time (s)');
ylabel('Amplitude');
title('Segment Display Waveform (min/max)');