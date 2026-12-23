# Wan2.2 本地部署引导（视频生成主力模型）

> 本工作流视频环节主力：本地 Wan2.2；在线模型仅作兜底（见 `3.AI视频生成-Wan22\4.在线兜底\`）。
> 官方仓库：github.com/Wan-Video/Wan2.2；权重：HuggingFace Wan-AI / ModelScope Wan-AI。

## 一、模型选型（按你的硬件对号入座）

| 模型 | 能力 | 分辨率/帧率 | 硬件门槛 | 本工作流用途 |
|---|---|---|---|---|
| Wan2.2-I2V-A14B | 图生视频（MoE双专家） | 720P/480P | 显存≥24GB（4090级）或大内存统一架构 | **主力**：分镜镜头逐条图生视频 |
| Wan2.2-T2V-A14B | 文生视频 | 720P/480P | 同上 | 空镜/氛围镜头（无首帧约束时） |
| Wan2.2-TI2V-5B | 文+图混合生视频 | **720P@24fps** | **消费级显卡可跑（4090）** | 显存不足时的主力替代 |
| Wan2.2-S2V-14B | 音频驱动（说话/口型） | 720P | 显存≥24GB | 台词镜头口型驱动（见口型指南） |
| Wan2.2-Animate-14B | 动作/姿态驱动 | 720P | 显存≥24GB | 打斗/舞蹈等复杂动作参考驱动 |

选型决策：显存≥24GB → I2V-A14B 主力 + S2V 口型；显存12–16GB → TI2V-5B 主力；统一内存大内存机器（如128GB）→ A14B 可跑但速度慢，接受批量过夜出片则可用。

## 二、部署路线（三选一）

### 路线A：ComfyUI（推荐，零代码）
1. 安装 ComfyUI 本体 → 管理器搜索安装 `ComfyUI-WanVideo-Wrapper`（或 Kijai 的 WanVideo 节点包）。
2. 下载权重：I2V-A14B（high/low 双专家ckpt）+ Wan2.2 VAE + 文本编码器（UMT5-XXL 或 wrapper 指定的 CLIP/T5）+ CLIP Vision（I2V 用）。
3. 载入官方/社区 I2V 工作流 json → 按 `1.参数设置\Wan2.2参数速查表.md` 填参。
4. 显存优化：wrapper 内开 blockswap/teacache/lightx2v 加速档；480P 出草稿、720P 出定稿。

### 路线B：官方仓库命令行
1. `git clone https://github.com/Wan-Video/Wan2.2` → 建 conda 环境 → `pip install -r requirements.txt`。
2. 按 README 下载对应任务权重目录。
3. 运行示例：
   - 图生视频：`python generate.py --task i2v-A14B --size 1280*720 --img2video --image 首帧.png --prompt 镜头描述.txt --ckpt_dir 权重目录`
   - 音频驱动：`--task s2v-14B` 加 `--audio 台词.mp3`
   （参数名以当日 README 为准，先跑通官方示例再换自己的素材）

### 路线C：Diffusers（Python 集成）
官方已提供 T2V-A14B / I2V-A14B / TI2V-5B 的 Diffusers 版权重，适合写批量脚本：分镜表 CSV → 循环出片 → 自动命名归档。

## 三、依赖组件清单（缺一不可）

- [ ] 模型权重（按选型）
- [ ] VAE（Wan2.2-VAE，压缩比16×16×4）
- [ ] 文本编码器（UMT5-XXL 多语言版，中文提示词必须用它）
- [ ] CLIP Vision（I2V/S2V 首帧编码）
- [ ] ffmpeg（尾帧抽取、拼接、补帧）
- [ ] 加速可选：LightX2V / cache-dit（Wan2.2 MoE 已适配）

## 四、部署验收（跑通才算环境就绪）

1. 官方示例图+示例提示词出 1 条 5s 视频：画面无崩、帧率正确、时长正确。
2. 用自己项目的角色板首帧+一句镜头描述出 1 条：角色脸与板一致。
3. 记录单条耗时进 `0.项目立项与环境搭建\2.生成环境搭建\环境验收记录.md`（复制同目录 `环境验收记录范本.md` 建表：模型/分辨率/耗时/显存占用+产能换算），用于产能排期。

## 五、常见故障

| 症状 | 处理 |
|---|---|
| 显存溢出 OOM | 降480P出草稿；开 blockswap/teacache； batch=1 |
| 中文提示词不生效 | 确认文本编码器为 UMT5 多语言版，非英文 T5 |
| 首帧不跟随 | 检查 CLIP Vision 是否加载、首帧分辨率与目标比例一致 |
| 出片闪烁 | steps 提高至 40；CFG 5.0；换 low-noise 专家权重完整加载 |
