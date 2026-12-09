# Python 补全中文说明

在 VS Code 的 Python 补全列表中, 带有「中文说明」的候选项会在右侧显示简体中文. 选中候选项仍然会插入原来的 Python 函数名. 原有的 Pylance 候选也可以使用.

## 安装

1. 安装 Microsoft 的 Python 和 Pylance 扩展.
2. 从仓库的 Releases 下载 `python-completion-zh-0.1.0.vsix`.
3. 在 VS Code 扩展面板的菜单里选择「从 VSIX 安装」, 打开刚下载的文件.

也可以在安装包所在目录执行下面的命令.

```powershell
code --install-extension .\python-completion-zh-0.1.0.vsix
```

## 使用

`startswith()`, `strip()`, `split()`, `open()` 等常用函数和方法带有离线译文. 没看到中文候选时, 可以再输入几个字母缩小补全范围.

要翻译其他已提供英文文档的候选项, 在 VS Code 命令面板运行「Python 补全中文说明: 启用 Copilot 翻译」, 然后完成 VS Code 的授权. 授权后, 扩展会把正在查看的说明正文交给 Copilot 翻译. 找不到文档、翻译超时或模型不可用时, 仍可看原说明.

## 本地打包

```powershell
npx @vscode/vsce package --allow-missing-repository --skip-license
```

扩展通过 [VS Code 补全接口](https://code.visualstudio.com/api/references/vscode-api#CompletionItemProvider) 添加中文候选. 说明正文和函数签名的呈现参考了 [PolyLingo](https://github.com/XingHehy/polylingo-vscode).
