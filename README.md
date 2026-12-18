# ulan_llm_infer

在 RK3588 / 幽兰本九奇内核上运行量化 LLM 的本地脚本与 Pi Agent 配置。

![pi-chat-sample](pi_config/pi-chat-sample.png)

## 背景

[happyme531](https://github.com/happyme531) 实现项目 [open_rknpu2_lm_infer](https://github.com/happyme531/open_rknpu2_lm_infer) ，完成的工作包括：

- 对 6 款模型做 W4A8/W8A8 混合精度量化适配；
- 定制 RKNPU2 推理引擎，使这些模型能在 RK3588 上运行。

本项目是在上述工作基础上，在幽兰本九奇内核系统上进行的模型下载、交互运行和 Pi Agent 接入配置。

如果 NPU 在 ulank6 内核上运行异常，可以先自行确认是否需要内核侧调整，需要时可以参考：

- [bin4re/ulank6-rknpu-patches](https://github.com/bin4re/ulank6-rknpu-patches)

## 六款模型
[Hugging Face - happyme531 主页](https://huggingface.co/happyme531)中可看到 `open_rknpu2_lm_infer` 项目配套的六款量化模型：
- MiniCPM-V 4.7 35B-A3B（文本 + 视觉，streaming MoE）
- MiniCPM5-15B-A2.5B（文本，MoE）
- Qwen3.5-4B（文本 + 视觉）
- Qwen3-4B（文本）
- MiniCPM5-2B（文本）
- Granite-4.2-3B（文本）

MiniCPM-V 4.7 35B 使用 streaming expert 时，项目脚本会在 `expert-stores/minicpmv47/` 下生成约 16G 的 `experts.npu`，首次运行需预留足够空间。

## 项目内容

```text
ulan_llm_infer/
├── chat_scripts/          # 六款模型交互聊天脚本
├── download_scripts/      # Hugging Face 镜像下载脚本
├── pi_config/             # Pi 的 models.json 和服务启动脚本
├── models/                # 模型权重
├── runtime/               # 上游 release 解压到这里
└── expert-stores/         # 35B expert store
```


## 1. 准备 runtime

`runtime/` 目录需要创建，交互聊天脚本和服务启动脚本会依赖此目录路径名，以下载 v0.14.0 为例：

```bash
cd /path/to/ulan_llm_infer
mkdir -p runtime
cd runtime

curl -fLO https://github.com/happyme531/open_rknpu2_lm_infer/releases/download/v0.14.0/open_rknpu2_lm_infer-v0.14.0-linux-aarch64.tar.gz
tar -xzf open_rknpu2_lm_infer-v0.14.0-linux-aarch64.tar.gz --strip-components=1
```

执行前可以先到 [open_rknpu2_lm_infer releases 页面](https://github.com/happyme531/open_rknpu2_lm_infer/releases) 确认是否有更新版本；如有，替换上面的版本号和文件名。

确认 runtime 路径存在：

```text
runtime/bin/open_rknpu2_lm_infer
```

`models/` 目录会由下载脚本自动创建；`expert-stores/minicpmv47/` 目录会由 35B 的 chat/serve 脚本自动创建，runtime 首次运行时在该目录生成 expert 数据。

## 2. 下载模型

模型统一放到 `models/`，下载源为 `hf-mirror.com`。脚本会查询模型文件列表，跳过已存在的文件，并下载到 `models/<模型名>/`。

```bash
./download_scripts/dl-minicpm-v4.7-35b-a3b-qqq-w4a8-mixed-ct.sh
./download_scripts/dl-minicpm-v4.7-35b-a3b-dspark.sh

./download_scripts/dl-minicpm5-15b-a2.5b-w4a8-qqq-sq.sh
./download_scripts/dl-minicpm5-15b-a2.5b-dspark.sh

./download_scripts/dl-qwen3.5-4b-w4a8-qqq-rot.sh
./download_scripts/dl-qwen3-4b-w4a8-qqq-rot.sh
./download_scripts/dl-minicpm5-2b-w4a8-qqq-rot.sh
./download_scripts/dl-granite-4.2-3b-w4a8-qqq-sq.sh
```

每个脚本对应一个模型；主模型和 DSpark draft 分开下载。

## 3. 交互对话

该终端 TUI 由上游 `open_rknpu2_lm_infer` 的 `chat` 子命令提供，本仓库脚本只负责选择模型和参数。运行脚本后会进入终端 TUI：输入问题后回车发送，`Shift+Enter` 换行，模型流式输出；生成过程中按 `Esc` 取消。底部状态栏会显示 prompt / cached / output token 数和结束原因，并支持 `/image PATH` 添加图片、`/reset` 清空上下文、`PgUp/PgDn` 翻页、`Ctrl+C` 退出。

每个模型一个脚本：

```bash
./chat_scripts/chat-minicpm-v4.7-35b-a3b-vlm-w4a8-stream-dspark3-skip0.1.sh
./chat_scripts/chat-minicpm5-15b-a2.5b-moe-w4a8-dspark3-skip0.1.sh
./chat_scripts/chat-qwen3.5-4b-vlm-w4a8.sh
./chat_scripts/chat-qwen3-4b-w4a8.sh
./chat_scripts/chat-minicpm5-2b-w4a8.sh
./chat_scripts/chat-granite-4.2-3b-w4a8.sh
```

脚本会定位项目根目录，调用 `runtime/bin/open_rknpu2_lm_infer`，并按模型加上对应的上下文、专家存储、DSpark 等参数。

- 上下文默认 4096；
- MiniCPM 15B / 35B 默认 `EXPERT_MIN_WEIGHT=0.1`，设为 `0` 可关闭专家跳过：
  ```bash
  EXPERT_MIN_WEIGHT=0 ./chat_scripts/chat-minicpm5-15b-a2.5b-moe-w4a8-dspark3-skip0.1.sh
  ```
- 需要思考模式时可在脚本后加 `--thinking`。

## 4. Pi Agent

Pi 是一个轻量、开源的终端 coding agent，核心工具是 `read`、`write`、`edit`、`bash`，系统提示较小，支持 OpenAI-compatible 自定义端点。它的项目地址是 [earendil-works/pi](https://github.com/earendil-works/pi)，Pi 通过本仓库 `pi_config/models.json` 连接本机 runtime 提供的 API。

先安装 Node.js 22.19+，再安装 Pi：

```bash
npm install -g --ignore-scripts @earendil-works/pi-coding-agent
```

把 Pi 配置复制到用户目录：

```bash
mkdir -p ~/.pi/agent
cp pi_config/models.json ~/.pi/agent/models.json
```

`pi_config/models.json` 把三款推荐模型映射到本地 OpenAI-compatible 服务：

1. MiniCPM-V 4.7 35B-A3B
2. MiniCPM5-15B-A2.5B
3. Qwen3.5-4B

启动模型服务，例如 35B：

```bash
./pi_config/serve-minicpm-v4.7-35b-a3b-w4a8-stream-dspark3.sh
```

另开一个终端运行 Pi：

```bash
pi
```

然后在 Pi 中：

```text
/model      # 选择服务端正在运行的那个模型
/thinking   # 开/关思考
```

`pi_config/serve-*.sh` 会根据模型设置上下文、expert/DSpark 等参数，并启动 OpenAI-compatible API；Pi 通过 `127.0.0.1:8080` 连接。

注意：

- 三个 serve 脚本共用 `127.0.0.1:8080`，一次只能启动一个；
- Pi 里选中的模型必须和 serve 启动的模型一致，可通过 `/model` 命令切换；
- MiniCPM-V 4.7 35B 和 Qwen3.5-4B 支持图片输入，Pi 中可以粘贴或拖入图片，或让其自行读取路径图片。
