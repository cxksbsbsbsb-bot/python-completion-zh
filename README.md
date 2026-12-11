# Python 补全中文说明 · VS Code

在 VS Code 里输入 `line.stri`, 就能在**自动补全列表右侧**看懂 `strip()` 是做什么的. 纯中文模式在候选名称前显示 VS Code 自带的类型图标. 选中后插入原有的 Python 内容.

**[下载 Windows x64 安装包 (.vsix)](https://github.com/cxksbsbsbsb-bot/python-completion-zh/releases/latest)** · [English summary](#english-summary) · [AI 项目摘要](llms.txt)

## 补全说明长什么样

假设 `line` 保存了一行日志文字. 输入下面的前缀, 在补全列表中选中带「中文说明」的那一项.

| 输入 | 候选项 | 右侧说明示例 |
| --- | --- | --- |
| `line.stri` | `strip` | 返回去掉首尾空白后的新字符串. |
| `line.spli` | `split` | 把字符串拆成一个列表. `sep` 指定分隔符. |
| `line.sta` | `startswith` | 检查字符串是否以 `prefix` 开头. |
| `stats.med` (`import statistics as stats`) | `median` | 返回一组数的中位数. |
| `pd.read_cs` (`import pandas as pd`) | `read_csv` | 读取 CSV 并返回 `DataFrame` 表格. |
| `record_co` | `record_count` | 显示 `record_count = 0  # 已读取的记录数` 中的「已读取的记录数」. |

离线目录覆盖 Python 保留关键字、内置类型、异常、容器和文件方法. v0.5.0 新增 709 条常用库成员说明, 包括 `pathlib`、`os`、`math`、`statistics`、`json`、`csv`、`datetime`、`re`、`collections`、`random`、`itertools`、`functools`、`time`、`sys`, 以及 Requests、HTTPX、NumPy、pandas、Matplotlib 中的常用接口. 支持 `import ... as ...` 和 `from ... import ...`, 并能识别 `Path(...)`、`np.array(...)` 和 `pd.DataFrame(...)` 等常见构造结果.

语言服务尚未提供定义来源时, 同名的内置符号和方法会显示有适用范围的 Python 用法参考. 目录没有收录的项目会按候选种类给出中文提示. 例如, 用户定义的变量会显示变量提示, 具体值由项目代码决定. 候选是否出现取决于 Pylance、当前代码和 Python 版本.

编辑器按当前文件和作用域查找变量首次定义的行尾 `#` 注释. 修改或删除这条注释后, 下次调出补全时即可看到更新. 重复赋值时, 提示仍显示首次定义的注释. 注释按源码显示, 当前缓冲区的注释在本地处理.

## 安装和试用 v0.6.0

1. 使用 Windows x64 的桌面版 VS Code 1.150 或更新版本, 安装 Microsoft 的 Python 和 Pylance 扩展.
2. 下载或构建 `python-completion-zh-0.6.0-win32-x64.vsix`, 在 VS Code 扩展面板的 `...` 菜单选「从 VSIX 安装」. 升级后重新加载当前窗口.
3. 在受信任的本地工作区打开一个 `.py` 文件, 输入 `line = "  模型A,120  "`, 然后换一行输入 `line.stri`. 如果你关了自动补全, 可以按 `Ctrl+Space` 调出列表.

也可以在安装包所在目录运行下面的命令.

```powershell
code --install-extension .\python-completion-zh-0.6.0-win32-x64.vsix
```

第三方库的候选来自当前 Python 环境和 Pylance. 在项目的解释器里装好对应库后, 即可查看已收录接口的中文说明.

## 导入新库的中文说明

在命令面板运行「Python 补全中文说明: 导入库说明」, 选择 UTF-8 的 `.s` 或 `.inc` 文件. 导入后重新调出补全即可看到说明, 重启 VS Code 后也能使用. 再次导入同名文件会更新这一份词库.

每行 `.asciz` 写四个引号内的值, 依次是模块路径、成员名、种类、中文说明. 下面这份文件可以直接导入. [示例词库](examples/library-docs.s)

```asm
.asciz "yaml", "", "module", "读取和生成 YAML 格式的配置数据."
.asciz "yaml", "safe_load", "function", "把 YAML 文本读取为 Python 可用的数据."
.asciz "yaml", "safe_dump", "function", "把 Python 数据转换成 YAML 文本."
```

- 模块摘要把成员名留空, 种类填 `module`. 普通成员可用 `function` (函数)、`class` (类)、`method` (方法)、`property` (属性) 或 `constant` (常量).
- 类成员的模块路径包含类名, 例如 `pkg.Reader` 的 `read` 方法. 模块路径写实际导入名, 例如 PyYAML 的路径写 `yaml`. 写成 `import yaml as y` 时, `y.safe_load` 也能找到对应说明.
- 可用 `#` 写数据文件的注释, 用 `\"` 写引号, 用 `\n` 换行. 说明按纯文本显示. 同一文件中的重复成员会提示对应行, 可修正后重新导入.
- 多份文件包含同一条说明时, 使用按文件名排序靠后的文件. 每份文件最多 2 MiB, 可以按库分别保存.
- 其他 VS Code 扩展可调用 `pythonCompletionZh.importLibraryDocs`, 把本地文件的 `vscode.Uri` 作为参数传入, 省去文件选择步骤.

## 补全列表只显示中文说明

纯中文模式会隐藏原始候选, 将词法名称和插入内容保留为 Python 形式. 右侧先使用离线中文说明.

<details>
<summary>展开 VS Code 工作区设置</summary>

把下方设置加入项目的 `.vscode/settings.json`. 已有 `[python]` 时, 把其中的选项合并进去.

```json
{
    "[python]": {
        "editor.suggest.showUsers": true,
        "editor.suggest.showIcons": false,
        "editor.suggest.showMethods": false,
        "editor.suggest.showFunctions": false,
        "editor.suggest.showConstructors": false,
        "editor.suggest.showFields": false,
        "editor.suggest.showVariables": false,
        "editor.suggest.showClasses": false,
        "editor.suggest.showStructs": false,
        "editor.suggest.showInterfaces": false,
        "editor.suggest.showModules": false,
        "editor.suggest.showProperties": false,
        "editor.suggest.showEvents": false,
        "editor.suggest.showOperators": false,
        "editor.suggest.showUnits": false,
        "editor.suggest.showValues": false,
        "editor.suggest.showConstants": false,
        "editor.suggest.showEnums": false,
        "editor.suggest.showEnumMembers": false,
        "editor.suggest.showKeywords": false,
        "editor.suggest.showWords": false,
        "editor.suggest.showColors": false,
        "editor.suggest.showFiles": false,
        "editor.suggest.showReferences": false,
        "editor.suggest.showFolders": false,
        "editor.suggest.showTypeParameters": false,
        "editor.suggest.showSnippets": false,
        "editor.suggest.showIssues": false
    }
}
```

</details>

## 用 Copilot 翻译其他方法

内置说明可以直接使用. 要翻译其他带英文文档的候选项, 在命令面板运行「Python 补全中文说明: 启用 Copilot 翻译」, 然后使用已登录的 GitHub Copilot 完成授权.

授权后, 扩展可以在选中有英文文档且缺少内置说明的候选项时, 把少于 4095 个 UTF-8 字节的说明正文交给 Copilot. 已经由 VS Code 授权过的 Copilot 访问可在升级后复用. 离线候选列表不调用 Copilot.

## English summary

**Python Completion ZH** adds Simplified Chinese documentation to the IntelliSense completion details pane for Python built-ins and popular libraries. It reads first-definition inline comments from the live editor buffer. The Windows x64 addon uses handwritten assembly for provider routing and catalog data, and Rust for the document index and lookup. VS Code supplies completion candidates, inserted text, ranges, and import edits.

Chinese-only mode uses the Python workspace settings above. The [project summary](llms.txt) lists the extension ID, native build, and available download.

## 构建 v0.6.0

在 Windows x64 上把 MinGW-w64 的 `bin` 目录加入 `PATH`, 安装 Rust 并添加 `x86_64-pc-windows-gnu` 目标. 在项目根目录运行下列命令. 显示列表时, 上游命令的预解析数量为 0. 用户变量的索引按编辑器文档版本缓存.

```powershell
rustup target add x86_64-pc-windows-gnu
$nativeBuild = Join-Path ([System.IO.Path]::GetTempPath()) ('completion-zh-' + [Guid]::NewGuid())
$nativeOut = Join-Path (Get-Location).ProviderPath 'native/win32-x64'
$rustSource = Join-Path (Get-Location).ProviderPath 'native/documentation.rs'
$mingwLinker = (Get-Command gcc.exe).Source
New-Item -ItemType Directory -Path $nativeBuild, $nativeOut -Force | Out-Null
$nativeParts = @('catalog', 'activate', 'provider')
$nativeObjects = @()
foreach ($part in $nativeParts) {
    $object = Join-Path $nativeBuild ($part + '.o')
    as.exe --64 -I native -o $object "native/$part.s"
    if ($LASTEXITCODE) { throw "Assembly failed for $part." }
    $nativeObjects += @('-C', ('link-arg=' + $object))
}
Push-Location -LiteralPath $nativeBuild
try {
    rustc --edition 2021 --target x86_64-pc-windows-gnu --crate-type cdylib `
        -C target-feature=+crt-static -C panic=abort -C opt-level=3 -C strip=symbols `
        -C 'link-arg=-Wl,--no-insert-timestamp' -C "linker=$mingwLinker" `
        @nativeObjects -o catalog.node $rustSource
    if ($LASTEXITCODE) { throw 'Native linking failed.' }
    Copy-Item -LiteralPath (Join-Path $nativeBuild 'catalog.node') -Destination $nativeOut -Force
} finally { Pop-Location }
npx @vscode/vsce package --target win32-x64 --out python-completion-zh-0.6.0-win32-x64.vsix --allow-missing-repository --skip-license
```

扩展使用 VS Code 的公共补全接口. [VS Code 补全接口](https://code.visualstudio.com/api/references/vscode-api#CompletionItemProvider)
