# ffmpeg 命令速查表（全阶段通用工具命令）

> 定位：GO3尾帧抽取/拼接、GO5预拼、GO6帧率检查、响度测量等零散操作的统一命令来源。
> 纪律：镜头阶段只做**轻操作**（抽帧/无损拼接/测量）；调色、转场精修、字幕一律留给剪映（阶段5/7），避免二次压缩损失画质。
> Windows注意：路径含中文/空格时用英文双引号包裹；下列命令均在项目目录打开终端执行。

## 一、抽帧（GO3步骤3.3尾帧链）

```bash
# 抽尾帧（最后一帧，用作下一镜头首帧）
ffmpeg -sseof -0.1 -i "E01_V01_L03_v2.mp4" -frames:v 1 -q:v 2 "尾帧\E01_V01_L03_尾帧.png"

# 抽首帧（核对首帧跟随）
ffmpeg -i "E01_V01_L03_v2.mp4" -frames:v 1 -q:v 2 "first.png"

# 抽指定秒的帧（穿帮定位）
ffmpeg -ss 6.5 -i "E01_V03_10s_v1.mp4" -frames:v 1 -q:v 2 "check.png"
```

## 二、拼接（GO3步骤3.5片段拼装，粗拼用；精拼仍在剪映）

```bash
# 同参数镜头无损拼接：先建 list.txt（每行一条，正斜杠）
# file 'E01_V01_L01_final.mp4'
# file 'E01_V01_L02_final.mp4'
ffmpeg -f concat -safe 0 -i list.txt -c copy "E01_V01_10s_v1.mp4"

# 参数不一致（分辨率/帧率混用）时强制重编码拼接
ffmpeg -i a.mp4 -i b.mp4 -filter_complex "[0:v]scale=1280:720,fps=24[v0];[1:v]scale=1280:720,fps=24[v1];[v0][v1]concat=n=2:v=1[v]" -map "[v]" out.mp4
```

## 三、转场与黑场（预览用；成片转场在剪映加）

```bash
# 叠化0.4s（offset=前段时长-0.4）
ffmpeg -i a.mp4 -i b.mp4 -filter_complex "[0:v][1:v]xfade=transition=fade:duration=0.4:offset=9.6[v]" -map "[v]" out.mp4

# 闪白：transition=fadewhite；集尾黑场：
ffmpeg -i in.mp4 -vf "fade=t=out:st=9.5:d=0.5:color=black" out.mp4
```

## 四、帧率/分辨率核对与转换（GO6步骤6.1判定）

```bash
# 查看流信息（分辨率/帧率/时长/码率）
ffprobe -v error -select_streams v:0 -show_entries stream=width,height,r_frame_rate,duration,bit_rate -of default=noprint_wrappers=1 "in.mp4"

# 帧率统一30fps（简单丢补帧；高质量补帧用RIFE/剪映，见放大超分手册）
ffmpeg -i in.mp4 -vf "fps=30" -c:a copy out.mp4
```

## 五、响度测量与归一（GO5步骤5.3 / GO7步骤7.2）

```bash
# 测量综合响度（看输出末尾 integrated loudness，目标 -14 LUFS）
ffmpeg -i "成片.mp4" -filter_complex ebur128 -f null -

# 一次归一到 -14 LUFS（真峰 -1.5dB）
ffmpeg -i in.mp4 -af "loudnorm=I=-14:TP=-1.5:LRA=11" -c:v copy out.mp4
```

## 六、音频操作（GO4辅助）

```bash
# 从视频提取音频为mp3
ffmpeg -i in.mp4 -vn -acodec libmp3lame -q:a 2 out.mp3

# 视频换音轨（画面无损复制）
ffmpeg -i video.mp4 -i audio.mp3 -c:v copy -map 0:v:0 -map 1:a:0 -shortest out.mp4

# 裁音频到镜头时长（路线A单镜头台词mp3核对）
ffmpeg -i line.mp3 -t 3 -c copy line_3s.mp3
```

## 七、预览与压缩（沟通/存档用）

```bash
# 低帧率GIF预览（发客户/记录问题用）
ffmpeg -ss 2 -t 4 -i in.mp4 -vf "fps=8,scale=480:-1" preview.gif

# 高压缩存档（母版另存，发布不用）
ffmpeg -i in.mp4 -c:v libx264 -crf 23 -preset slow -c:a aac -b:a 128k archive.mp4
```

## 八、使用纪律

1. 定稿镜头文件**只读**：所有命令输出新文件名，不覆盖 `_final`。
2. `-c copy` 优先（无损、快）；必须重编码时 crf≤18 保画质。
3. 命令与输出文件记入镜头清单表备注列，可复现。
4. 批量场景写进脚本（见 `3.AI视频生成-Wan22\2.生成与验收\批量出片脚本指南.md`），不手敲循环。
