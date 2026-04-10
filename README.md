# MATLAB 音频数据与预处理项目

## 模块列表

1. **load_audio.m**: 读取音频文件并获取元数据。  
2. **channel_resample.m**: 单/双通道统一和重采样。  
3. **dc_normalize.m**: 去直流分量和幅值归一化。  
4. **filter_preemphasis.m**: 高通/带通滤波和预加重。  
5. **get_audio_segment.m**: 长音频分段读取和波形显示抽样。  
6. **preprocess_audio.m**: 整合以上模块的主预处理流水线。  

## 使用说明

1. 调用 `load_audio(filePath)` 读取音频文件。  
2. 创建配置结构体 `cfg`，示例:
```matlab
cfg.targetFs = 16000;
cfg.channelMode = 'mean';
cfg.normalizeMode = 'peak';
cfg.filterMode = 'highpass';
cfg.hpCutoff = 80;
cfg.preEmphasis = true;
cfg.preEmphasisAlpha = 0.97;
```
3. 调用 `preprocess_audio(audioObj, cfg)` 获取标准化处理后的音频。  
4. 对于长音频，可使用 `get_audio_segment` 和 `get_display_wave` 分段读取与绘图。  

## 技术/方法总结

- MATLAB 原生函数 (`audioread`, `resample`, `designfilt`, `filtfilt`)  
- 预加重滤波: `y[n] = x[n] - alpha * x[n-1]`  
- 分段缓存 + 多级抽样用于长音频显示  
- 输出统一结构体，便于后续特征提取或GUI使用  

## 优缺点

- **优点**: 简单、稳定、开发快速、可复用  
- **缺点**: 对超长音频需分段处理；滤波和重采样需调节参数；峰值归一化对尖峰敏感