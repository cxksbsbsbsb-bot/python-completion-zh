# Python 补全中文说明 · VS Code

在 VS Code 里输入 `line.stri`, 就能在**自动补全列表右侧**看懂 `strip()` 是做什么的. 中文候选保留 Python 函数名、参数、返回类型和原来的补全文字, 适合边写代码边学 Python.

**[直接下载 v0.1.0 安装包 (.vsix)](https://github.com/cxksbsbsbsb-bot/python-completion-zh/releases/download/v0.1.0/python-completion-zh-0.1.0.vsix)** · [发布说明](https://github.com/cxksbsbsbsb-bot/python-completion-zh/releases/tag/v0.1.0) · [English summary](#english-summary) · [AI 项目摘要](llms.txt)

## 补全说明长什么样

假设 `line` 保存了一行日志文字. 输入下面的前缀, 在补全列表中选中带「中文说明」的那一项.

| 输入 | 候选项 | 右侧说明示例 |
| --- | --- | --- |
| `line.stri` | `strip` | 返回去掉首尾空白后的新字符串. |
| `line.spli` | `split` | 把字符串拆成一个列表. `sep` 指定分隔符. |
| `line.sta` | `startswith` | 检查字符串是否以 `prefix` 开头. |

这些说明可以离线显示, `open()`、`len()` 和一些常用的列表、字典方法也有内置说明. 原来的 Pylance 候选仍然可选, 同名项可以通过「中文说明」标记区分.

## 安装和试用

1. 使用桌面版 VS Code 1.95 或更新版本, 安装 Microsoft 的 Python 和 Pylance 扩展.
2. 下载 `python-completion-zh-0.1.0.vsix` 后, 在 VS Code 扩展面板的 `...` 菜单选「从 VSIX 安装」.
3. 在受信任的本地工作区打开一个 `.py` 文件, 输入 `line = "  模型A,120  "`, 然后换一行输入 `line.stri`. 如果你关了自动补全, 可以按 `Ctrl+Space` 调出列表.

也可以在安装包所在目录运行下面的命令.

```powershell
code --install-extension .\python-completion-zh-0.1.0.vsix
```

已在 Windows 的 VS Code 1.149.1 和 Pylance 2026.4.1 上验证 `startswith()`、`strip()`、`split()` 和 `open()` 的中文候选.

## 用 Copilot 翻译其他方法

内置说明可以直接使用. 要翻译其他带英文文档的候选项, 在命令面板运行「Python 补全中文说明: 启用 Copilot 翻译」, 然后使用已登录的 GitHub Copilot 完成授权.

授权后, 扩展会把正在查看的候选项说明正文交给 Copilot, 译文缓存在当前会话中. 原始说明缺失、超时或模型不可用时, 可以继续查看原候选. 如果一开始找不到中文候选, 试着多输入几个字母缩小补全范围.

## English summary

**Python Completion ZH** adds Simplified Chinese documentation to the **IntelliSense completion details pane** for Python in desktop VS Code. It uses Pylance completion results to provide entries labeled `中文说明` and keeps the original completion behavior. Common Python methods have offline explanations. Other eligible English docstrings can use GitHub Copilot after the user grants access.

The current package is a VSIX available on GitHub Releases. The [project summary for AI coding assistants](llms.txt) lists the extension ID, requirements, capabilities, and download links.

## 本地打包

```powershell
npx @vscode/vsce package --allow-missing-repository --skip-license
```

扩展通过 VS Code 的补全接口添加带中文说明的候选项. 说明正文和函数签名的呈现参考了 PolyLingo. [VS Code 补全接口](https://code.visualstudio.com/api/references/vscode-api#CompletionItemProvider) · [PolyLingo](https://github.com/XingHehy/polylingo-vscode)
