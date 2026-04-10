classdef AudioTool < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                matlab.ui.Figure
        SelectAudioFileButton   matlab.ui.control.Button
        StartRecordingButton    matlab.ui.control.Button
        StopRecordingButton     matlab.ui.control.Button
        PlayAudioButton         matlab.ui.control.Button
        ExportAudioButton       matlab.ui.control.Button
        FilePathTextArea        matlab.ui.control.TextArea
        Axes                    matlab.ui.control.UIAxes
       
    end

    %声明事件
    events 
        DateChangedEvent;
    end

    % Properties that correspond to app data
    properties (Access = private)
        AudioData       % 音频数据
        Fs              % 采样率
        Recorder        % 录音对象
        FilePath        % 文件路径
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: SelectAudioFileButton
        function SelectAudioFileButtonPushed(app, event)
            [file, path] = uigetfile({'*.wav;*.mp3;*.flac', '音频文件'}, '选择音频文件');
            if isequal(file, 0)
                return;
            end
            
            app.FilePath = fullfile(path, file);
            
            % 读取音频文件
            [app.AudioData, app.Fs] = audioread(app.FilePath);
            notify(app,'DateChangedEent');
            
            % 更新文本框
            app.FilePathTextArea.Value = app.FilePath;
            
            % 显示波形
            app.displayWaveform();
            
            % 启用播放和导出按钮
            app.PlayAudioButton.Enable = 'on';
            app.ExportAudioButton.Enable = 'on';
        end

        % Button pushed function: StartRecordingButton
        function StartRecordingButtonPushed(app, event)
            % 创建录音对象
            app.Recorder = audiorecorder(44100, 16, 1);
            
            % 开始录音
            record(app.Recorder);
            
            % 更新按钮状态
            app.StartRecordingButton.Enable = 'off';
            app.StopRecordingButton.Enable = 'on';
        end

        % Button pushed function: StopRecordingButton
        function StopRecordingButtonPushed(app, event)
            % 停止录音
            stop(app.Recorder);
            
            % 获取录音数据
            app.AudioData = getaudiodata(app.Recorder);
            app.Fs = get(app.Recorder, 'SampleRate');
            
            % 保存录音到临时文件
            temp_file = fullfile(tempdir, 'recording.wav');
            audiowrite(temp_file, app.AudioData, app.Fs);
            app.FilePath = temp_file;
            
            % 更新文本框
            app.FilePathTextArea.Value = ['录音文件: ' temp_file];
            
            % 显示波形
            app.displayWaveform();
            
            % 更新按钮状态
            app.StartRecordingButton.Enable = 'on';
            app.StopRecordingButton.Enable = 'off';
            app.PlayAudioButton.Enable = 'on';
            app.ExportAudioButton.Enable = 'on';
        end

        % Button pushed function: PlayAudioButton
        function PlayAudioButtonPushed(app, event)
            if ~isempty(app.AudioData)
                sound(app.AudioData, app.Fs);
            end
        end

        % Button pushed function: ExportAudioButton
        function ExportAudioButtonPushed(app, event)
            if ~isempty(app.AudioData)
                [file, path] = uiputfile({'*.wav', 'WAV文件 (*.wav)'}, '导出音频文件');
                if ~isequal(file, 0)
                    export_path = fullfile(path, file);
                    audiowrite(export_path, app.AudioData, app.Fs);
                    msgbox('音频导出成功！', '导出完成');
                end
            end
        end
        
        % 显示波形函数
        function displayWaveform(app)
            if ~isempty(app.AudioData)
                y = app.AudioData;
                fs = app.Fs;
                t = (0:length(y)-1)/fs;
                
                % 清除之前的图形
                cla(app.Axes);
                
                % 绘制波形
                plot(app.Axes, t, y);
                title(app.Axes, '音频波形');
                xlabel(app.Axes, '时间 (秒)');
                ylabel(app.Axes, '幅度');
                grid(app.Axes, 'on');
            end
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 700 500];
            app.UIFigure.Name = '音频处理工具';

            % Create SelectAudioFileButton
            app.SelectAudioFileButton = uibutton(app.UIFigure, 'push');
            app.SelectAudioFileButton.ButtonPushedFcn = createCallbackFcn(app, @SelectAudioFileButtonPushed, true);
            app.SelectAudioFileButton.Position = [50 400 150 40];
            app.SelectAudioFileButton.Text = '选择音频文件';

            % Create StartRecordingButton
            app.StartRecordingButton = uibutton(app.UIFigure, 'push');
            app.StartRecordingButton.ButtonPushedFcn = createCallbackFcn(app, @StartRecordingButtonPushed, true);
            app.StartRecordingButton.Position = [220 400 150 40];
            app.StartRecordingButton.Text = '开始录音';

            % Create StopRecordingButton
            app.StopRecordingButton = uibutton(app.UIFigure, 'push');
            app.StopRecordingButton.ButtonPushedFcn = createCallbackFcn(app, @StopRecordingButtonPushed, true);
            app.StopRecordingButton.Position = [390 400 150 40];
            app.StopRecordingButton.Text = '停止录音';
            app.StopRecordingButton.Enable = 'off';

            % Create PlayAudioButton
            app.PlayAudioButton = uibutton(app.UIFigure, 'push');
            app.PlayAudioButton.ButtonPushedFcn = createCallbackFcn(app, @PlayAudioButtonPushed, true);
            app.PlayAudioButton.Position = [560 400 150 40];
            app.PlayAudioButton.Text = '播放音频';
            app.PlayAudioButton.Enable = 'off';

            % Create ExportAudioButton
            app.ExportAudioButton = uibutton(app.UIFigure, 'push');
            app.ExportAudioButton.ButtonPushedFcn = createCallbackFcn(app, @ExportAudioButtonPushed, true);
            app.ExportAudioButton.Position = [305 300 150 40];
            app.ExportAudioButton.Text = '导出音频';
            app.ExportAudioButton.Enable = 'off';

            % Create FilePathTextArea
            app.FilePathTextArea = uitextarea(app.UIFigure);
            app.FilePathTextArea.Position = [50 350 660 30];
            app.FilePathTextArea.Value = '未选择文件';
            app.FilePathTextArea.Editable = 'off';

            % Create Axes
            app.Axes = uiaxes(app.UIFigure);
            app.Axes.Position = [50 50 660 250];
            title(app.Axes, '音频波形');
            xlabel(app.Axes, '时间 (秒)');
            ylabel(app.Axes, '幅度');

            % Show the figure after all components are created
            app.UIFigure.Visible = 'off';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = AudioTool

            % Create UIFigure and components
            createComponents(app);

            % Register the app with App Designer
            %registerApp(app, app.UIFigure);

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.UIFigure);
        end

        %读取数据
        function tdate = getAudioDate(app)
            tdate = app.AudioData;
        end

        function tdate = getFs(app)
            tdate = app.Fs;
        end

        %写入数据
        function setAudioDate(app,tdate)
            app.AudioData = tdate;
        end

        function setFs(app,tdate)
            app.Fs = tdate;
        end

        function setFilePath(app,tdate)
            app.FilePath = tdate;
        end
 
    end
end