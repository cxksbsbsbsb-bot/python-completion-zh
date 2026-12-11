# UTF-8 catalog used by catalog.s. The five IDs in each name slot are
# keyword, builtin, method, module, and qualified standard-library name.
# Slot placement uses FNV-1a and linear probing. A zero name offset is empty.
.section .rdata,"dr"
.equ CATALOG_MASK, 511
.equ DOCUMENT_COUNT, 360

.global catalog_strings
catalog_strings:
    .byte 0

doc_1: .asciz "文本候选. 选中后会插入这段文本."
doc_2: .asciz "方法候选. 方法属于对象, 通常写成 `对象.方法(...)` 来调用."
doc_3: .asciz "函数候选. 可以在名字后写括号, 按函数定义传入参数."
doc_4: .asciz "构造器候选. 用于构造或初始化对象."
doc_5: .asciz "字段候选. 字段保存对象上的一项数据."
doc_6: .asciz "变量候选. 这个名字引用一个值, 可以在定义处查看值是怎样得到的."
doc_7: .asciz "类候选. 类定义一类对象的数据和行为, 通常可以用括号创建实例."
doc_8: .asciz "接口候选. 接口用来描述对象应提供哪些属性或方法."
doc_9: .asciz "模块候选. 可以导入模块, 再使用模块提供的名称."
doc_10: .asciz "属性候选. 可以通过 `对象.属性` 读取对象公开的值."
doc_11: .asciz "单位候选. 它在当前代码提供的上下文中表示一个单位."
doc_12: .asciz "值候选. 选中后会在当前位置插入一个值."
doc_13: .asciz "枚举候选. 枚举把一组具有固定名称的值组织在一起."
doc_14: .asciz "关键字候选. 它在这里具有语法用途."
doc_15: .asciz "代码片段候选. 选中后会插入一段代码模板, 可按 Tab 在占位处切换."
doc_16: .asciz "颜色候选. 选中后会在代码中插入相应的颜色值."
doc_17: .asciz "文件候选. 它表示可以在这里引用的文件."
doc_18: .asciz "引用候选. 它指向另一个名称或项目."
doc_19: .asciz "文件夹候选. 它表示可以在这里引用的目录."
doc_20: .asciz "枚举成员候选. 它代表枚举中一个有固定名称的值."
doc_21: .asciz "常量候选. 它表示通常保持不变的值."
doc_22: .asciz "结构候选. 它表示一个组织相关字段的数据类型."
doc_23: .asciz "事件候选. 它表示可订阅或处理的事件."
doc_24: .asciz "运算符候选. 它在表达式中执行比较、计算或其他语法操作."
doc_25: .asciz "类型参数候选. 它在类型注解中代表一个由使用方确定的类型."
doc_26: .asciz "用户候选. 选中后会插入对应内容."
doc_27: .asciz "问题引用候选. 它指向开发工具里的一条问题记录."
doc_28: .asciz "此项可在当前位置补全. 可以跳转到定义查看具体用法."
doc_29: .asciz "布尔值, 表示假. 例如 `3 > 5` 的结果是 `False`."
doc_30: .asciz "表示没有值. 可以用 `value is None` 检查一个变量是否保存了 `None`."
doc_31: .asciz "布尔值, 表示真. 例如 `3 < 5` 的结果是 `True`."
doc_32: .asciz "把两个条件连起来. 只有左边为真时, 才会继续判断右边."
doc_33: .asciz "在 `import`、`with` 或 `except` 中给对象指定一个名字. 例如 `import json as j`."
doc_34: .asciz "检查一个条件. 为假时引发 `AssertionError`."
doc_35: .asciz "与 `def`、`for` 或 `with` 连用, 定义或使用异步操作."
doc_36: .asciz "在异步函数中等待一个异步操作完成, 并取得结果."
doc_37: .asciz "立即结束当前最内层循环, 跳到循环之后."
doc_38: .asciz "定义一个类, 用来组织一类对象的数据和方法."
doc_39: .asciz "跳过当前这一次循环的剩余代码, 继续下一次循环."
doc_40: .asciz "定义函数. 函数名后写参数列表和冒号, 下方缩进写函数体."
doc_41: .asciz "删除名称、对象属性或容器中的项目. 例如 `del scores[0]`."
doc_42: .asciz "前面条件都为假时, 再检查一个条件. 写在 `if` 后面."
doc_43: .asciz "在 `if` 中处理前面条件都为假的情况. 也可以跟在循环或 `try` 后面."
doc_44: .asciz "处理 `try` 代码块中引发的指定异常."
doc_45: .asciz "在退出 `try` 结构时执行清理代码, 无论有没有引发异常."
doc_46: .asciz "逐项遍历可迭代对象. 例如 `for name in names:` 依次取出各个名称."
doc_47: .asciz "与 `import` 连用时, 指定要从哪个模块导入名称. 例如 `from pathlib import Path`."
doc_48: .asciz "在函数里声明某个名字属于模块作用域, 以便给它重新赋值."
doc_49: .asciz "检查条件. 条件为真时, 执行 `if` 下方缩进的代码."
doc_50: .asciz "导入一个模块或其中的名称. 例如 `import json`."
doc_51: .asciz "检查元素是否在容器里, 例如 `\"A\" in models`. 在 `for` 中也用来引出遍历对象."
doc_52: .asciz "检查两边是否引用同一个对象. 常见写法是 `value is None`."
doc_53: .asciz "定义只有一个表达式的匿名函数. 例如 `lambda x: x + 1`."
doc_54: .asciz "在内部函数中声明某个名字来自外层函数, 以便给它重新赋值."
doc_55: .asciz "对真假判断取反. 例如 `not True` 得到 `False`."
doc_56: .asciz "把两个条件连起来. 只有左边为假时, 才会继续判断右边."
doc_57: .asciz "占位语句. 运行时不执行操作, 可以用来暂时留空一个代码块."
doc_58: .asciz "主动引发异常. 例如 `raise ValueError(\"数量有误\")`."
doc_59: .asciz "结束当前函数, 并把结果交给调用者. 不写结果时返回 `None`."
doc_60: .asciz "把可能引发异常的代码放入 `try` 代码块, 再用 `except` 处理或用 `finally` 清理."
doc_61: .asciz "只要条件为真就重复执行代码. 每次循环前都会重新检查条件."
doc_62: .asciz "用上下文管理器管理资源. 例如 `with open(...) as file:` 会在离开代码块时关闭文件."
doc_63: .asciz "从生成器产出一个值并暂停. 下一次取值时, 函数从暂停位置继续."
doc_64: .asciz "在 `case _:` 模式中匹配任意值, 同时不绑定一个变量名."
doc_65: .asciz "在 `match` 中定义一个匹配分支, 可以按值、类型或结构匹配."
doc_66: .asciz "在 `lazy import` 或 `lazy from ... import ...` 中延迟实际导入, 直到首次使用导入的名称. 需要 Python 3.15 或更新版本."
doc_67: .asciz "按值或结构匹配对象, 并执行第一个匹配的 `case` 分支."
doc_68: .asciz "在类型别名语句里定义类型别名. 例如 `type UserId = int`, 需要 Python 3.12 或更新版本."
doc_69: .asciz "**Python 内置 `BaseException` 的用法**\n\n所有内置异常的基类. 普通应用异常通常继承 `Exception`.\n\n同名的项目定义以其自身说明为准."
doc_70: .asciz "**Python 内置 `BaseExceptionGroup` 的用法**\n\n把多个异常放入同一个异常组, 允许其中包含直接继承 `BaseException` 的异常.\n\n同名的项目定义以其自身说明为准."
doc_71: .asciz "**Python 内置 `Exception` 的用法**\n\n大多数普通异常的基类. 自定义业务错误通常继承它.\n\n同名的项目定义以其自身说明为准."
doc_72: .asciz "**Python 内置 `ExceptionGroup` 的用法**\n\n包含多个普通异常的异常组. 可以用 `except*` 按组内异常类型处理.\n\n同名的项目定义以其自身说明为准."
doc_73: .asciz "**Python 内置 `GeneratorExit` 的用法**\n\n生成器关闭时收到的信号, 用来结束生成器并清理资源.\n\n同名的项目定义以其自身说明为准."
doc_74: .asciz "**Python 内置 `KeyboardInterrupt` 的用法**\n\n用户中断了程序, 例如在终端按下 `Ctrl+C`.\n\n同名的项目定义以其自身说明为准."
doc_75: .asciz "**Python 内置 `SystemExit` 的用法**\n\n请求退出 Python 解释器. 调用 `sys.exit()` 时会引发此异常.\n\n同名的项目定义以其自身说明为准."
doc_76: .asciz "**Python 内置 `ArithmeticError` 的用法**\n\n算术错误的基类, 包括除零和某些溢出错误.\n\n同名的项目定义以其自身说明为准."
doc_77: .asciz "**Python 内置 `AssertionError` 的用法**\n\n断言失败. `assert` 后面的条件为假时会引发此异常.\n\n同名的项目定义以其自身说明为准."
doc_78: .asciz "**Python 内置 `AttributeError` 的用法**\n\n找不到要访问的属性或方法. 例如把字符串方法写错了名字.\n\n同名的项目定义以其自身说明为准."
doc_79: .asciz "**Python 内置 `BufferError` 的用法**\n\n缓冲区操作无法完成.\n\n同名的项目定义以其自身说明为准."
doc_80: .asciz "**Python 内置 `EOFError` 的用法**\n\n读取时已经到达输入末尾. 例如 `input()` 要读一行, 但输入已经结束.\n\n同名的项目定义以其自身说明为准."
doc_81: .asciz "**Python 内置 `ImportError` 的用法**\n\n导入失败. Python 找不到模块, 或模块中没有要导入的名称.\n\n同名的项目定义以其自身说明为准."
doc_82: .asciz "**Python 内置 `ImportCycleError` 的用法**\n\n导入模块时出现循环依赖.\n\n同名的项目定义以其自身说明为准."
doc_83: .asciz "**Python 内置 `LookupError` 的用法**\n\n查找错误的基类, 包括索引越界和找不到字典键.\n\n同名的项目定义以其自身说明为准."
doc_84: .asciz "**Python 内置 `MemoryError` 的用法**\n\n没有足够的内存完成操作.\n\n同名的项目定义以其自身说明为准."
doc_85: .asciz "**Python 内置 `NameError` 的用法**\n\n当前作用域找不到这个名字. 可以检查变量名拼写和赋值位置.\n\n同名的项目定义以其自身说明为准."
doc_86: .asciz "**Python 内置 `OSError` 的用法**\n\n操作系统相关错误的基类, 例如文件读写或网络连接失败.\n\n同名的项目定义以其自身说明为准."
doc_87: .asciz "**Python 内置 `EnvironmentError` 的用法**\n\n`OSError` 的旧别名, 表示操作系统或输入输出错误.\n\n同名的项目定义以其自身说明为准."
doc_88: .asciz "**Python 内置 `IOError` 的用法**\n\n`OSError` 的旧别名, 常见于旧代码中的文件读写错误处理.\n\n同名的项目定义以其自身说明为准."
doc_89: .asciz "**Python 内置 `WindowsError` 的用法**\n\nWindows 上 `OSError` 的旧别名.\n\n同名的项目定义以其自身说明为准."
doc_90: .asciz "**Python 内置 `ReferenceError` 的用法**\n\n通过弱引用访问的对象已经被回收.\n\n同名的项目定义以其自身说明为准."
doc_91: .asciz "**Python 内置 `RuntimeError` 的用法**\n\n程序运行时出现错误, 当前情况没有更明确的内置异常类型.\n\n同名的项目定义以其自身说明为准."
doc_92: .asciz "**Python 内置 `StopAsyncIteration` 的用法**\n\n异步迭代已经结束, 没有下一项.\n\n同名的项目定义以其自身说明为准."
doc_93: .asciz "**Python 内置 `StopIteration` 的用法**\n\n迭代已经结束. 例如迭代器中的元素已经取完, 再调用 `next()` 就可能遇到它.\n\n同名的项目定义以其自身说明为准."
doc_94: .asciz "**Python 内置 `SyntaxError` 的用法**\n\n代码的语法无效, 例如漏了括号或冒号.\n\n同名的项目定义以其自身说明为准."
doc_95: .asciz "**Python 内置 `SystemError` 的用法**\n\nPython 解释器检测到内部错误.\n\n同名的项目定义以其自身说明为准."
doc_96: .asciz "**Python 内置 `TypeError` 的用法**\n\n值的类型不适合当前操作. 例如尝试把整数和字符串直接相加.\n\n同名的项目定义以其自身说明为准."
doc_97: .asciz "**Python 内置 `ValueError` 的用法**\n\n值的类型合适, 但内容无效. 例如 `int(\"abc\")` 无法把这段文字转换为整数.\n\n同名的项目定义以其自身说明为准."
doc_98: .asciz "**Python 内置 `Warning` 的用法**\n\nPython 警告类别的基类.\n\n同名的项目定义以其自身说明为准."
doc_99: .asciz "**Python 内置 `FloatingPointError` 的用法**\n\n浮点数运算失败.\n\n同名的项目定义以其自身说明为准."
doc_100: .asciz "**Python 内置 `OverflowError` 的用法**\n\n运算结果超出了该操作可表示的范围.\n\n同名的项目定义以其自身说明为准."
doc_101: .asciz "**Python 内置 `ZeroDivisionError` 的用法**\n\n除法或取余时, 除数为 `0`.\n\n同名的项目定义以其自身说明为准."
doc_102: .asciz "**Python 内置 `BytesWarning` 的用法**\n\n和字节数据或缓冲区使用有关的警告.\n\n同名的项目定义以其自身说明为准."
doc_103: .asciz "**Python 内置 `DeprecationWarning` 的用法**\n\n正在使用已弃用的功能. 新代码宜改用替代写法.\n\n同名的项目定义以其自身说明为准."
doc_104: .asciz "**Python 内置 `EncodingWarning` 的用法**\n\n字符编码相关的警告, 例如读写文本时依赖默认编码.\n\n同名的项目定义以其自身说明为准."
doc_105: .asciz "**Python 内置 `FutureWarning` 的用法**\n\n某个特性将改变行为或被弃用, 提醒程序使用者留意.\n\n同名的项目定义以其自身说明为准."
doc_106: .asciz "**Python 内置 `ImportWarning` 的用法**\n\n模块导入过程中可能有问题的警告.\n\n同名的项目定义以其自身说明为准."
doc_107: .asciz "**Python 内置 `PendingDeprecationWarning` 的用法**\n\n某个特性计划在未来弃用的警告.\n\n同名的项目定义以其自身说明为准."
doc_108: .asciz "**Python 内置 `ResourceWarning` 的用法**\n\n资源使用相关的警告, 例如文件打开后未关闭.\n\n同名的项目定义以其自身说明为准."
doc_109: .asciz "**Python 内置 `RuntimeWarning` 的用法**\n\n程序运行时出现可疑行为的警告.\n\n同名的项目定义以其自身说明为准."
doc_110: .asciz "**Python 内置 `SyntaxWarning` 的用法**\n\n代码语法可以读取, 但某处写法可能有问题.\n\n同名的项目定义以其自身说明为准."
doc_111: .asciz "**Python 内置 `UnicodeWarning` 的用法**\n\nUnicode 文字处理相关的警告.\n\n同名的项目定义以其自身说明为准."
doc_112: .asciz "**Python 内置 `UserWarning` 的用法**\n\n由应用代码主动发出的普通警告.\n\n同名的项目定义以其自身说明为准."
doc_113: .asciz "**Python 内置 `BlockingIOError` 的用法**\n\n非阻塞输入输出暂时无法继续, 因为现在执行会需要等待.\n\n同名的项目定义以其自身说明为准."
doc_114: .asciz "**Python 内置 `ChildProcessError` 的用法**\n\n对子进程执行的操作失败.\n\n同名的项目定义以其自身说明为准."
doc_115: .asciz "**Python 内置 `ConnectionError` 的用法**\n\n网络连接错误的基类.\n\n同名的项目定义以其自身说明为准."
doc_116: .asciz "**Python 内置 `FileExistsError` 的用法**\n\n要新建的文件或目录已经存在.\n\n同名的项目定义以其自身说明为准."
doc_117: .asciz "**Python 内置 `FileNotFoundError` 的用法**\n\n找不到指定的文件或目录. 可以检查路径和文件名.\n\n同名的项目定义以其自身说明为准."
doc_118: .asciz "**Python 内置 `InterruptedError` 的用法**\n\n系统操作被信号中断.\n\n同名的项目定义以其自身说明为准."
doc_119: .asciz "**Python 内置 `IsADirectoryError` 的用法**\n\n传入的是目录, 但这个操作需要文件.\n\n同名的项目定义以其自身说明为准."
doc_120: .asciz "**Python 内置 `NotADirectoryError` 的用法**\n\n这个操作需要目录, 但给出的路径不是目录.\n\n同名的项目定义以其自身说明为准."
doc_121: .asciz "**Python 内置 `PermissionError` 的用法**\n\n当前账号没有权限执行这个操作.\n\n同名的项目定义以其自身说明为准."
doc_122: .asciz "**Python 内置 `ProcessLookupError` 的用法**\n\n找不到指定的进程.\n\n同名的项目定义以其自身说明为准."
doc_123: .asciz "**Python 内置 `TimeoutError` 的用法**\n\n等待超时. 操作在允许的等待时间内没有完成, 例如网络请求一直未返回.\n\n同名的项目定义以其自身说明为准."
doc_124: .asciz "**Python 内置 `IndentationError` 的用法**\n\n代码缩进有误. 可以检查这一行和前面的代码块是否对齐.\n\n同名的项目定义以其自身说明为准."
doc_125: .asciz "**Python 内置 `IndexError` 的用法**\n\n索引超出了序列范围. 例如长度为 `2` 的列表只有索引 `0` 和 `1`.\n\n同名的项目定义以其自身说明为准."
doc_126: .asciz "**Python 内置 `KeyError` 的用法**\n\n找不到指定的键. 例如访问字典里不存在的模型名.\n\n同名的项目定义以其自身说明为准."
doc_127: .asciz "**Python 内置 `ModuleNotFoundError` 的用法**\n\n找不到要导入的模块. 可以检查模块名、安装情况和当前 Python 环境.\n\n同名的项目定义以其自身说明为准."
doc_128: .asciz "**Python 内置 `NotImplementedError` 的用法**\n\n这个函数或方法还没有实现, 调用时无法执行所需操作.\n\n同名的项目定义以其自身说明为准."
doc_129: .asciz "**Python 内置 `PythonFinalizationError` 的用法**\n\nPython 正在退出, 此时无法再启动或继续这个操作.\n\n同名的项目定义以其自身说明为准."
doc_130: .asciz "**Python 内置 `RecursionError` 的用法**\n\n递归调用得太深, 超过了 Python 的限制.\n\n同名的项目定义以其自身说明为准."
doc_131: .asciz "**Python 内置 `UnboundLocalError` 的用法**\n\n函数里的局部变量还没赋值, 就已经被读取了.\n\n同名的项目定义以其自身说明为准."
doc_132: .asciz "**Python 内置 `UnicodeError` 的用法**\n\nUnicode 文字处理错误的基类.\n\n同名的项目定义以其自身说明为准."
doc_133: .asciz "**Python 内置 `BrokenPipeError` 的用法**\n\n管道或连接的接收端已关闭, 写入时失败.\n\n同名的项目定义以其自身说明为准."
doc_134: .asciz "**Python 内置 `ConnectionAbortedError` 的用法**\n\n连接过程被中止.\n\n同名的项目定义以其自身说明为准."
doc_135: .asciz "**Python 内置 `ConnectionRefusedError` 的用法**\n\n目标端拒绝了连接请求.\n\n同名的项目定义以其自身说明为准."
doc_136: .asciz "**Python 内置 `ConnectionResetError` 的用法**\n\n连接被对端重置, 无法继续传输.\n\n同名的项目定义以其自身说明为准."
doc_137: .asciz "**Python 内置 `TabError` 的用法**\n\n缩进混用了空格和 Tab, Python 无法把它们一致地对齐.\n\n同名的项目定义以其自身说明为准."
doc_138: .asciz "**Python 内置 `UnicodeDecodeError` 的用法**\n\n解码失败. 输入字节无法按指定编码转换成文字.\n\n同名的项目定义以其自身说明为准."
doc_139: .asciz "**Python 内置 `UnicodeEncodeError` 的用法**\n\n编码失败. 指定编码无法表示其中某些文字.\n\n同名的项目定义以其自身说明为准."
doc_140: .asciz "**Python 内置 `UnicodeTranslateError` 的用法**\n\n转换 Unicode 文字时出现错误.\n\n同名的项目定义以其自身说明为准."
doc_141: .asciz "**Python 内置 `tuple` 的用法**\n\n创建元组. 元组按顺序存放元素, 创建后不能给某个位置重新赋值.\n\n同名的项目定义以其自身说明为准."
doc_142: .asciz "**Python 内置 `type` 的用法**\n\n传入一个对象时, 返回它的类型. 例如 `type(123)` 返回 `int`.\n\n同名的项目定义以其自身说明为准."
doc_143: .asciz "**Python 内置 `list` 的用法**\n\n创建列表. 列表按顺序存放元素, 可以修改、追加或移除元素.\n\n同名的项目定义以其自身说明为准."
doc_144: .asciz "**Python 内置 `dict` 的用法**\n\n创建字典, 用来按键保存和查找对应的值.\n\n同名的项目定义以其自身说明为准."
doc_145: .asciz "**Python 内置 `set` 的用法**\n\n创建集合. 集合保存互不重复的元素, 常用于去重和查找某项是否存在.\n\n同名的项目定义以其自身说明为准."
doc_146: .asciz "**Python 内置 `frozenset` 的用法**\n\n创建不可修改的集合.\n\n同名的项目定义以其自身说明为准."
doc_147: .asciz "**Python 内置 `str` 的用法**\n\n创建字符串. 可以把数值等对象转成文字, 也可以按指定编码解码字节.\n\n同名的项目定义以其自身说明为准."
doc_148: .asciz "**Python 内置 `bytes` 的用法**\n\n创建不可修改的字节序列. 字节值是 `0` 到 `255` 之间的整数.\n\n同名的项目定义以其自身说明为准."
doc_149: .asciz "**Python 内置 `bytearray` 的用法**\n\n创建可修改的字节序列.\n\n同名的项目定义以其自身说明为准."
doc_150: .asciz "**Python 内置 `bool` 的用法**\n\n返回布尔值 `True` 或 `False`, 用来表示真假.\n\n同名的项目定义以其自身说明为准."
doc_151: .asciz "**Python 内置 `int` 的用法**\n\n把数值或可解析的字符串转换为整数. 例如 `int(\"70\")` 得到 `70`.\n\n同名的项目定义以其自身说明为准."
doc_152: .asciz "**Python 内置 `float` 的用法**\n\n把字符串或数字转换为浮点数, 例如 `float(\"2.5\")`.\n\n同名的项目定义以其自身说明为准."
doc_153: .asciz "**Python 内置 `complex` 的用法**\n\n创建复数, 可以接收实部和虚部, 也可以解析复数字符串.\n\n同名的项目定义以其自身说明为准."
doc_154: .asciz "**Python 内置 `range` 的用法**\n\n生成一段有规律的整数序列. `range(3)` 依次给出 `0`、`1` 和 `2`.\n\n同名的项目定义以其自身说明为准."
doc_155: .asciz "**Python 内置 `enumerate` 的用法**\n\n遍历时同时给出序号和当前元素. 序号默认从 `0` 开始.\n\n同名的项目定义以其自身说明为准."
doc_156: .asciz "**Python 内置 `zip` 的用法**\n\n把多个可迭代对象相同位置的元素配成元组. 默认到最短的一组结束.\n\n同名的项目定义以其自身说明为准."
doc_157: .asciz "**Python 内置 `filter` 的用法**\n\n保留使条件函数返回真的元素, 返回迭代器.\n\n同名的项目定义以其自身说明为准."
doc_158: .asciz "**Python 内置 `map` 的用法**\n\n对每项数据应用同一个函数, 返回包含结果的迭代器.\n\n同名的项目定义以其自身说明为准."
doc_159: .asciz "**Python 内置 `object` 的用法**\n\nPython 类层次结构的基础类.\n\n同名的项目定义以其自身说明为准."
doc_160: .asciz "**Python 内置 `memoryview` 的用法**\n\n为支持缓冲区的对象创建视图, 可以在很多场景下直接查看原数据.\n\n同名的项目定义以其自身说明为准."
doc_161: .asciz "**Python 内置 `slice` 的用法**\n\n创建一个切片对象, 记录开始位置、结束位置和步长.\n\n同名的项目定义以其自身说明为准."
doc_162: .asciz "**Python 内置 `property` 的用法**\n\n在类中定义属性访问方式, 例如读取属性时调用一个方法.\n\n同名的项目定义以其自身说明为准."
doc_163: .asciz "**Python 内置 `classmethod` 的用法**\n\n把方法定义为类方法. 它的第一个参数会自动接收类, 通常命名为 `cls`.\n\n同名的项目定义以其自身说明为准."
doc_164: .asciz "**Python 内置 `staticmethod` 的用法**\n\n把方法定义为静态方法. 调用时不会自动传入实例或类.\n\n同名的项目定义以其自身说明为准."
doc_165: .asciz "**Python 内置 `super` 的用法**\n\n继续按方法解析顺序查找方法. 常用来调用父类实现.\n\n同名的项目定义以其自身说明为准."
doc_166: .asciz "**Python 内置 `abs` 的用法**\n\n返回数值的绝对值. 例如 `abs(-5)` 得到 `5`.\n\n同名的项目定义以其自身说明为准."
doc_167: .asciz "**Python 内置 `all` 的用法**\n\n所有元素都为真时返回 `True`. 空的可迭代对象也返回 `True`.\n\n同名的项目定义以其自身说明为准."
doc_168: .asciz "**Python 内置 `any` 的用法**\n\n至少一个元素为真时返回 `True`. 空的可迭代对象返回 `False`.\n\n同名的项目定义以其自身说明为准."
doc_169: .asciz "**Python 内置 `aiter` 的用法**\n\n从异步可迭代对象获取异步迭代器.\n\n同名的项目定义以其自身说明为准."
doc_170: .asciz "**Python 内置 `anext` 的用法**\n\n取得异步迭代器的下一项. 可以提供结束时使用的默认值.\n\n同名的项目定义以其自身说明为准."
doc_171: .asciz "**Python 内置 `ascii` 的用法**\n\n返回对象的 ASCII 文字表示, 把非 ASCII 字符写成转义形式.\n\n同名的项目定义以其自身说明为准."
doc_172: .asciz "**Python 内置 `bin` 的用法**\n\n返回整数的二进制字符串, 通常以 `0b` 开头.\n\n同名的项目定义以其自身说明为准."
doc_173: .asciz "**Python 内置 `breakpoint` 的用法**\n\n调用调试器的断点入口.\n\n同名的项目定义以其自身说明为准."
doc_174: .asciz "**Python 内置 `callable` 的用法**\n\n判断对象能不能像函数一样加括号调用.\n\n同名的项目定义以其自身说明为准."
doc_175: .asciz "**Python 内置 `chr` 的用法**\n\n用 Unicode 码点查出对应的字符. 例如 `chr(65)` 得到 `\"A\"`.\n\n同名的项目定义以其自身说明为准."
doc_176: .asciz "**Python 内置 `compile` 的用法**\n\n把 Python 源代码编译成代码对象, 供后续执行或求值.\n\n同名的项目定义以其自身说明为准."
doc_177: .asciz "**Python 内置 `delattr` 的用法**\n\n从对象上删除指定名称的属性.\n\n同名的项目定义以其自身说明为准."
doc_178: .asciz "**Python 内置 `dir` 的用法**\n\n列出当前作用域的名称, 或列出指定对象上的属性名称.\n\n同名的项目定义以其自身说明为准."
doc_179: .asciz "**Python 内置 `divmod` 的用法**\n\n同时计算商和余数, 返回两项组成的元组.\n\n同名的项目定义以其自身说明为准."
doc_180: .asciz "**Python 内置 `eval` 的用法**\n\n对 Python 表达式求值并返回结果.\n\n同名的项目定义以其自身说明为准."
doc_181: .asciz "**Python 内置 `exec` 的用法**\n\n执行一段 Python 语句或代码对象.\n\n同名的项目定义以其自身说明为准."
doc_182: .asciz "**Python 内置 `format` 的用法**\n\n按给定的格式规则把一个值转换为字符串.\n\n同名的项目定义以其自身说明为准."
doc_183: .asciz "**Python 内置 `getattr` 的用法**\n\n根据名字读取对象属性. 属性不存在时可以返回指定的默认值.\n\n同名的项目定义以其自身说明为准."
doc_184: .asciz "**Python 内置 `globals` 的用法**\n\n返回保存当前全局变量的字典.\n\n同名的项目定义以其自身说明为准."
doc_185: .asciz "**Python 内置 `hasattr` 的用法**\n\n判断对象上有没有指定名称的属性.\n\n同名的项目定义以其自身说明为准."
doc_186: .asciz "**Python 内置 `hash` 的用法**\n\n返回对象的整数哈希值. 字典和集合用哈希值辅助查找对象.\n\n同名的项目定义以其自身说明为准."
doc_187: .asciz "**Python 内置 `help` 的用法**\n\n查看 Python 对象、模块或主题的帮助说明.\n\n同名的项目定义以其自身说明为准."
doc_188: .asciz "**Python 内置 `hex` 的用法**\n\n返回整数的十六进制字符串, 通常以 `0x` 开头.\n\n同名的项目定义以其自身说明为准."
doc_189: .asciz "**Python 内置 `id` 的用法**\n\n返回对象的身份标识. 同一个对象在存活期间的标识保持一致.\n\n同名的项目定义以其自身说明为准."
doc_190: .asciz "**Python 内置 `isinstance` 的用法**\n\n判断对象是否属于指定类型或其子类.\n\n同名的项目定义以其自身说明为准."
doc_191: .asciz "**Python 内置 `issubclass` 的用法**\n\n判断一个类是否是另一个类的子类, 或就是同一个类.\n\n同名的项目定义以其自身说明为准."
doc_192: .asciz "**Python 内置 `iter` 的用法**\n\n从可迭代对象获取一个迭代器, 供逐项读取.\n\n同名的项目定义以其自身说明为准."
doc_193: .asciz "**Python 内置 `locals` 的用法**\n\n返回当前作用域里局部变量的字典.\n\n同名的项目定义以其自身说明为准."
doc_194: .asciz "**Python 内置 `max` 的用法**\n\n返回最大的一项. 可以用 `key` 指定用什么来比较.\n\n同名的项目定义以其自身说明为准."
doc_195: .asciz "**Python 内置 `min` 的用法**\n\n返回最小的一项. 可以用 `key` 指定用什么来比较.\n\n同名的项目定义以其自身说明为准."
doc_196: .asciz "**Python 内置 `next` 的用法**\n\n取得迭代器的下一项. 没有下一项时, 可以返回指定的默认值.\n\n同名的项目定义以其自身说明为准."
doc_197: .asciz "**Python 内置 `oct` 的用法**\n\n返回整数的八进制字符串, 通常以 `0o` 开头.\n\n同名的项目定义以其自身说明为准."
doc_198: .asciz "**Python 内置 `ord` 的用法**\n\n取得字符的 Unicode 码点. 例如 `ord(\"A\")` 得到 `65`.\n\n同名的项目定义以其自身说明为准."
doc_199: .asciz "**Python 内置 `pow` 的用法**\n\n计算乘方. 传入第三个参数时, 再按该参数取余.\n\n同名的项目定义以其自身说明为准."
doc_200: .asciz "**Python 内置 `repr` 的用法**\n\n返回适合观察和调试的对象文字表示. 字符串中的换行通常会显示成 `\\n`.\n\n同名的项目定义以其自身说明为准."
doc_201: .asciz "**Python 内置 `reversed` 的用法**\n\n返回一个从后往前读取元素的迭代器.\n\n同名的项目定义以其自身说明为准."
doc_202: .asciz "**Python 内置 `round` 的用法**\n\n把数值舍入到指定的小数位数. 恰好居中时会向偶数方向舍入.\n\n同名的项目定义以其自身说明为准."
doc_203: .asciz "**Python 内置 `setattr` 的用法**\n\n按名字给对象设置属性值.\n\n同名的项目定义以其自身说明为准."
doc_204: .asciz "**Python 内置 `sorted` 的用法**\n\n返回排好序的新列表. 可以用 `key` 指定比较依据, 用 `reverse=True` 反向排序.\n\n同名的项目定义以其自身说明为准."
doc_205: .asciz "**Python 内置 `sum` 的用法**\n\n把可迭代对象中的数值加起来. `start` 是起始值, 默认是 `0`.\n\n同名的项目定义以其自身说明为准."
doc_206: .asciz "**Python 内置 `vars` 的用法**\n\n查看对象的属性字典. 省略对象时查看当前局部变量.\n\n同名的项目定义以其自身说明为准."
doc_207: .asciz "**Python 内置 `__import__` 的用法**\n\nPython 的底层导入函数. 一般代码使用 `import` 或 `importlib.import_module()`.\n\n同名的项目定义以其自身说明为准."
doc_208: .asciz "**Python 常见方法 `startswith` 的用法**\n\n检查字符串是否以 `prefix` 开头. 匹配返回 `True`, 否则返回 `False`.\n\n`prefix` 可以是一段文字, 也可以是由多个前缀组成的元组. `start` 和 `end` 可限定检查范围, `end` 对应的位置不包含在范围内.\n\n具体行为由这个对象的类型决定."
doc_209: .asciz "**Python 常见方法 `endswith` 的用法**\n\n检查字符串是否以 `suffix` 结尾. 匹配返回 `True`, 否则返回 `False`.\n\n`suffix` 可以是一段文字或一个元组. `start` 和 `end` 可限定检查范围.\n\n具体行为由这个对象的类型决定."
doc_210: .asciz "**Python 常见方法 `strip` 的用法**\n\n返回去掉首尾空白后的新字符串.\n\n如果传入 `chars`, 就从首尾去掉其中列出的字符. 例如 `\" 5100\\n\".strip()` 得到 `\"5100\"`.\n\n具体行为由这个对象的类型决定."
doc_211: .asciz "**Python 常见方法 `lstrip` 的用法**\n\n返回去掉开头空白后的新字符串. 如果传入 `chars`, 就从开头去掉其中列出的字符.\n\n具体行为由这个对象的类型决定."
doc_212: .asciz "**Python 常见方法 `rstrip` 的用法**\n\n返回去掉末尾空白后的新字符串. 如果传入 `chars`, 就从末尾去掉其中列出的字符.\n\n具体行为由这个对象的类型决定."
doc_213: .asciz "**Python 常见方法 `split` 的用法**\n\n把字符串拆成一个列表. `sep` 指定分隔符. 默认按空白拆分.\n\n`maxsplit` 指定最多拆几次, 默认 `-1` 表示不限次数. 例如 `\"模型A,120\".split(\",\")` 得到 `[\"模型A\", \"120\"]`.\n\n具体行为由这个对象的类型决定."
doc_214: .asciz "**Python 常见方法 `rsplit` 的用法**\n\n把字符串拆成一个列表. 指定 `maxsplit` 后, 从右边开始计算拆分次数. `sep` 指定分隔符, 默认按空白拆分.\n\n具体行为由这个对象的类型决定."
doc_215: .asciz "**Python 常见方法 `splitlines` 的用法**\n\n按换行位置拆分字符串, 返回每一行组成的列表. `keepends=True` 时保留每行的换行符.\n\n具体行为由这个对象的类型决定."
doc_216: .asciz "**Python 常见方法 `join` 的用法**\n\n把多段文字拼成一个字符串, 并在相邻两项之间插入当前字符串作为分隔符. 例如 `\",\".join([\"A\", \"B\"])` 得到 `\"A,B\"`.\n\n具体行为由这个对象的类型决定."
doc_217: .asciz "**Python 常见方法 `replace` 的用法**\n\n返回替换后的新字符串. `old` 是要找的内容, `new` 是替换成的内容. `count` 可限制替换次数.\n\n具体行为由这个对象的类型决定."
doc_218: .asciz "**Python 常见方法 `find` 的用法**\n\n查找子字符串第一次出现的位置. 找到时返回从 `0` 开始的索引, 找不到时返回 `-1`. `start` 和 `end` 可限定查找范围.\n\n具体行为由这个对象的类型决定."
doc_219: .asciz "**Python 常见方法 `lower` 的用法**\n\n返回转换为小写的新字符串.\n\n具体行为由这个对象的类型决定."
doc_220: .asciz "**Python 常见方法 `upper` 的用法**\n\n返回转换为大写的新字符串.\n\n具体行为由这个对象的类型决定."
doc_221: .asciz "**Python 常见方法 `swapcase` 的用法**\n\n返回交换大小写后的新字符串. 大写改成小写, 小写改成大写.\n\n具体行为由这个对象的类型决定."
doc_222: .asciz "**Python 常见方法 `isdigit` 的用法**\n\n如果字符串非空并且每个字符都是数字字符, 返回 `True`, 否则返回 `False`.\n\n具体行为由这个对象的类型决定."
doc_223: .asciz "**Python 常见方法 `append` 的用法**\n\n把一个元素加到列表末尾. 这个操作会修改原列表, 返回 `None`.\n\n具体行为由这个对象的类型决定."
doc_224: .asciz "**Python 常见方法 `extend` 的用法**\n\n依次把可迭代对象中的元素加到列表末尾. 这个操作会修改原列表, 返回 `None`.\n\n具体行为由这个对象的类型决定."
doc_225: .asciz "**Python 常见方法 `get` 的用法**\n\n按键从字典取值. 键不存在时返回 `default`, 默认值为 `None`.\n\n具体行为由这个对象的类型决定."
doc_226: .asciz "**Python 常见方法 `items` 的用法**\n\n返回一个可以遍历字典键值对的视图. 使用 `for` 循环时, 每次可以取出一个键和它对应的值.\n\n具体行为由这个对象的类型决定."
doc_227: .asciz "**Python 常见方法 `keys` 的用法**\n\n返回一个可以遍历字典所有键的视图.\n\n具体行为由这个对象的类型决定."
doc_228: .asciz "**Python 常见方法 `values` 的用法**\n\n返回一个可以遍历字典所有值的视图.\n\n具体行为由这个对象的类型决定."
doc_229: .asciz "**Python 内置 `open` 的用法**\n\n打开文件并返回文件对象. `mode` 控制读写方式, `encoding` 指定文本编码. 常用模式有 `r` (读取), `w` (覆盖写入) 和 `a` (追加写入).\n\n同名的项目定义以其自身说明为准."
doc_230: .asciz "**Python 内置 `len` 的用法**\n\n返回对象中元素的个数. 例如 `len([10, 20])` 得到 `2`.\n\n同名的项目定义以其自身说明为准."
doc_231: .asciz "**Python 内置 `input` 的用法**\n\n读取用户输入的一行, 返回字符串. 可以传入 `prompt` 来显示输入提示.\n\n同名的项目定义以其自身说明为准."
doc_232: .asciz "**Python 内置 `print` 的用法**\n\n把值显示出来. `sep` 控制多个值之间的分隔符, `end` 控制最后追加什么, 默认是换行.\n\n同名的项目定义以其自身说明为准."
doc_233: .asciz "**Python 常见方法 `partition` 的用法**\n\n在分隔符首次出现的位置把字符串分成前段、分隔符和后段, 返回三项元组.\n\n具体行为由这个对象的类型决定."
doc_234: .asciz "**Python 常见方法 `rpartition` 的用法**\n\n在分隔符最后出现的位置把字符串分成三项, 返回前段、分隔符和后段.\n\n具体行为由这个对象的类型决定."
doc_235: .asciz "**Python 常见方法 `removeprefix` 的用法**\n\n如果字符串以指定文字开头, 返回去掉这段开头后的字符串.\n\n具体行为由这个对象的类型决定."
doc_236: .asciz "**Python 常见方法 `removesuffix` 的用法**\n\n如果字符串以指定文字结尾, 返回去掉这段结尾后的字符串.\n\n具体行为由这个对象的类型决定."
doc_237: .asciz "**Python 常见方法 `capitalize` 的用法**\n\n返回首字符大写、其余字母小写的新字符串.\n\n具体行为由这个对象的类型决定."
doc_238: .asciz "**Python 常见方法 `casefold` 的用法**\n\n返回适合忽略大小写比较的字符串, 可以处理更多 Unicode 字符的大小写变体.\n\n具体行为由这个对象的类型决定."
doc_239: .asciz "**Python 常见方法 `title` 的用法**\n\n返回每个单词的首字母大写、其余部分小写的新字符串.\n\n具体行为由这个对象的类型决定."
doc_240: .asciz "**Python 常见方法 `encode` 的用法**\n\n按指定编码把字符串转换成字节, 默认编码是 UTF-8.\n\n具体行为由这个对象的类型决定."
doc_241: .asciz "**Python 常见方法 `decode` 的用法**\n\n按指定编码把字节转换成字符串, 默认编码是 UTF-8.\n\n具体行为由这个对象的类型决定."
doc_242: .asciz "**Python 常见方法 `isalnum` 的用法**\n\n检查非空字符串里的字符是否全部为字母或数字.\n\n具体行为由这个对象的类型决定."
doc_243: .asciz "**Python 常见方法 `isalpha` 的用法**\n\n检查非空字符串里的字符是否全部为字母类字符.\n\n具体行为由这个对象的类型决定."
doc_244: .asciz "**Python 常见方法 `isdecimal` 的用法**\n\n检查非空字符串里的字符是否全部为十进制数字字符.\n\n具体行为由这个对象的类型决定."
doc_245: .asciz "**Python 常见方法 `isspace` 的用法**\n\n检查非空字符串里的字符是否全部为空白字符.\n\n具体行为由这个对象的类型决定."
doc_246: .asciz "**Python 常见方法 `rfind` 的用法**\n\n从右侧查找最后一次出现的位置. 找不到时返回 `-1`.\n\n具体行为由这个对象的类型决定."
doc_247: .asciz "**Python 常见方法 `count` 的用法**\n\n统计指定内容出现了几次. 在字符串中统计互不重叠的子字符串.\n\n具体行为由这个对象的类型决定."
doc_248: .asciz "**Python 常见方法 `index` 的用法**\n\n返回指定内容第一次出现的位置. 找不到时引发 `ValueError`.\n\n具体行为由这个对象的类型决定."
doc_249: .asciz "**Python 常见方法 `insert` 的用法**\n\n把元素插入列表的指定索引之前, 后续元素会向后移.\n\n具体行为由这个对象的类型决定."
doc_250: .asciz "**Python 常见方法 `remove` 的用法**\n\n从列表中移除第一个与给定值相等的元素. 找不到时引发 `ValueError`.\n\n具体行为由这个对象的类型决定."
doc_251: .asciz "**Python 常见方法 `pop` 的用法**\n\n取出一个元素并将其从容器删除. 列表按索引取出, 字典按键取出.\n\n具体行为由这个对象的类型决定."
doc_252: .asciz "**Python 常见方法 `clear` 的用法**\n\n清空容器中的所有元素. 这个操作会修改原容器.\n\n具体行为由这个对象的类型决定."
doc_253: .asciz "**Python 常见方法 `copy` 的用法**\n\n创建浅拷贝. 新旧容器分开存放, 内部元素仍可引用同一对象.\n\n具体行为由这个对象的类型决定."
doc_254: .asciz "**Python 常见方法 `sort` 的用法**\n\n直接修改列表中的元素顺序. 默认升序, 可用 `key` 指定依据, 用 `reverse=True` 设为降序.\n\n具体行为由这个对象的类型决定."
doc_255: .asciz "**Python 常见方法 `reverse` 的用法**\n\n直接反转列表中元素的顺序.\n\n具体行为由这个对象的类型决定."
doc_256: .asciz "**Python 常见方法 `setdefault` 的用法**\n\n查询字典中的键. 如果键不存在, 先把键和默认值写入字典再返回默认值.\n\n具体行为由这个对象的类型决定."
doc_257: .asciz "**Python 常见方法 `update` 的用法**\n\n修改现有容器. 字典写入传入的键值对, 集合加入传入的元素.\n\n具体行为由这个对象的类型决定."
doc_258: .asciz "**Python 常见方法 `popitem` 的用法**\n\n移除并返回字典中的最后一个键值对. 字典为空时引发 `KeyError`.\n\n具体行为由这个对象的类型决定."
doc_259: .asciz "**Python 常见方法 `add` 的用法**\n\n把元素加入集合. 已有相同元素时, 集合大小不变.\n\n具体行为由这个对象的类型决定."
doc_260: .asciz "**Python 常见方法 `discard` 的用法**\n\n如果集合里有该元素, 就删除它. 没有时也可以继续运行.\n\n具体行为由这个对象的类型决定."
doc_261: .asciz "**Python 常见方法 `union` 的用法**\n\n返回并集, 包含任意一个参与集合里的元素.\n\n具体行为由这个对象的类型决定."
doc_262: .asciz "**Python 常见方法 `intersection` 的用法**\n\n返回交集, 只包含各参与集合都有的元素.\n\n具体行为由这个对象的类型决定."
doc_263: .asciz "**Python 常见方法 `difference` 的用法**\n\n返回差集, 保留当前集合中其他集合没有的元素.\n\n具体行为由这个对象的类型决定."
doc_264: .asciz "**Python 常见方法 `read` 的用法**\n\n从文件或数据流读取内容. 文本模式返回字符串, 二进制模式返回字节.\n\n具体行为由这个对象的类型决定."
doc_265: .asciz "**Python 常见方法 `readline` 的用法**\n\n从流中读取一行. 有行尾换行符时通常会一起返回.\n\n具体行为由这个对象的类型决定."
doc_266: .asciz "**Python 常见方法 `readlines` 的用法**\n\n读取剩余各行, 返回行组成的列表.\n\n具体行为由这个对象的类型决定."
doc_267: .asciz "**Python 常见方法 `write` 的用法**\n\n把数据写到文件或数据流. 字符串或字节应与打开方式相符.\n\n具体行为由这个对象的类型决定."
doc_268: .asciz "**Python 常见方法 `writelines` 的用法**\n\n逐条写入多项数据. 需要换行时, 在数据中加换行符.\n\n具体行为由这个对象的类型决定."
doc_269: .asciz "**Python 常见方法 `close` 的用法**\n\n关闭文件或流并释放相关资源. 用 `with` 打开的文件会自动关闭.\n\n具体行为由这个对象的类型决定."
doc_270: .asciz "**Python 常见方法 `seek` 的用法**\n\n改变文件或流的读写位置.\n\n具体行为由这个对象的类型决定."
doc_271: .asciz "**Python 常见方法 `tell` 的用法**\n\n返回文件或流当前的读写位置.\n\n具体行为由这个对象的类型决定."
doc_272: .asciz "**Python 常见方法 `flush` 的用法**\n\n把已缓冲的输出送往底层文件或流.\n\n具体行为由这个对象的类型决定."
doc_273: .asciz "**标准库 `collections` 的用法**\n\n集合工具, 提供计数器 `Counter`、双端队列 `deque` 等容器.\n\n同名的项目定义以其自身说明为准."
doc_274: .asciz "**标准库 `csv` 的用法**\n\n读写以逗号等字符分隔的表格文件.\n\n同名的项目定义以其自身说明为准."
doc_275: .asciz "**标准库 `datetime` 的用法**\n\n表示和处理日期、时间、时区和时间差.\n\n同名的项目定义以其自身说明为准."
doc_276: .asciz "**标准库 `functools` 的用法**\n\n提供包装函数、缓存结果和固定函数参数等工具.\n\n同名的项目定义以其自身说明为准."
doc_277: .asciz "**标准库 `io` 的用法**\n\n提供用于文本和字节读写的流工具.\n\n同名的项目定义以其自身说明为准."
doc_278: .asciz "**标准库 `itertools` 的用法**\n\n提供组合、过滤或生成迭代数据的工具.\n\n同名的项目定义以其自身说明为准."
doc_279: .asciz "**标准库 `json` 的用法**\n\n在 Python 对象和 JSON 文本之间转换, 常用于配置和 API 数据.\n\n同名的项目定义以其自身说明为准."
doc_280: .asciz "**标准库 `math` 的用法**\n\n提供数学函数和常量, 例如平方根和圆周率.\n\n同名的项目定义以其自身说明为准."
doc_281: .asciz "**标准库 `os` 的用法**\n\n提供文件系统、环境变量等操作系统接口.\n\n同名的项目定义以其自身说明为准."
doc_282: .asciz "**标准库 `pathlib` 的用法**\n\n用路径对象表示文件和目录, 也可以读取、写入和查找文件.\n\n同名的项目定义以其自身说明为准."
doc_283: .asciz "**标准库 `random` 的用法**\n\n提供通用伪随机数和抽样工具.\n\n同名的项目定义以其自身说明为准."
doc_284: .asciz "**标准库 `re` 的用法**\n\n用正则表达式搜索、匹配和替换文本.\n\n同名的项目定义以其自身说明为准."
doc_285: .asciz "**标准库 `statistics` 的用法**\n\n提供平均数、中位数、方差等统计工具.\n\n同名的项目定义以其自身说明为准."
doc_286: .asciz "**标准库 `sys` 的用法**\n\n读取解释器信息、命令行参数, 或访问标准输入和输出.\n\n同名的项目定义以其自身说明为准."
doc_287: .asciz "**标准库 `time` 的用法**\n\n读取时间、计算运行耗时或让程序暂停.\n\n同名的项目定义以其自身说明为准."
doc_288: .asciz "**标准库 `typing` 的用法**\n\n提供类型注解相关的工具.\n\n同名的项目定义以其自身说明为准."
doc_289: .asciz "**标准库 `collections.Counter` 的用法**\n\n按元素计数的字典式容器. 例如 `Counter([\"A\", \"A\", \"B\"])` 记录 `A` 有 2 个.\n\n同名的项目定义以其自身说明为准."
doc_290: .asciz "**标准库 `collections.deque` 的用法**\n\n双端队列, 适合在左右两端添加或移除元素.\n\n同名的项目定义以其自身说明为准."
doc_291: .asciz "**标准库 `csv.reader` 的用法**\n\n逐行读取表格, 每行默认返回字符串列表.\n\n同名的项目定义以其自身说明为准."
doc_292: .asciz "**标准库 `csv.DictReader` 的用法**\n\n逐行读取表格, 每行以列名为键返回一个字典.\n\n同名的项目定义以其自身说明为准."
doc_293: .asciz "**标准库 `csv.writer` 的用法**\n\n把一行行数据写成分隔格式的文本.\n\n同名的项目定义以其自身说明为准."
doc_294: .asciz "**标准库 `datetime.date` 的用法**\n\n表示一个日期, 包含年、月、日.\n\n同名的项目定义以其自身说明为准."
doc_295: .asciz "**标准库 `datetime.datetime` 的用法**\n\n表示同时带日期和时刻的值.\n\n同名的项目定义以其自身说明为准."
doc_296: .asciz "**标准库 `datetime.timedelta` 的用法**\n\n表示两个日期或时刻之间的时间差.\n\n同名的项目定义以其自身说明为准."
doc_297: .asciz "**标准库 `functools.cache` 的用法**\n\n保存函数的历史结果, 供相同参数的后续调用直接使用.\n\n同名的项目定义以其自身说明为准."
doc_298: .asciz "**标准库 `functools.lru_cache` 的用法**\n\n缓存近期的函数调用结果, 可以设置缓存大小上限.\n\n同名的项目定义以其自身说明为准."
doc_299: .asciz "**标准库 `functools.partial` 的用法**\n\n预先填好一部分函数参数, 生成一个便于后续调用的对象.\n\n同名的项目定义以其自身说明为准."
doc_300: .asciz "**标准库 `io.StringIO` 的用法**\n\n创建内存中的文本流, 可以像读写文本文件一样使用.\n\n同名的项目定义以其自身说明为准."
doc_301: .asciz "**标准库 `io.BytesIO` 的用法**\n\n创建内存中的二进制流, 用于读写字节.\n\n同名的项目定义以其自身说明为准."
doc_302: .asciz "**标准库 `itertools.chain` 的用法**\n\n按顺序遍历多个可迭代对象, 像遍历同一份数据一样.\n\n同名的项目定义以其自身说明为准."
doc_303: .asciz "**标准库 `itertools.product` 的用法**\n\n依次生成来自各组输入的所有位置组合, 即笛卡尔积.\n\n同名的项目定义以其自身说明为准."
doc_304: .asciz "**标准库 `itertools.islice` 的用法**\n\n按索引范围从可迭代对象逐项取值, 无需先创建完整列表.\n\n同名的项目定义以其自身说明为准."
doc_305: .asciz "**标准库 `json.load` 的用法**\n\n从文件或文件式对象读取 JSON, 返回解析后的 Python 对象.\n\n同名的项目定义以其自身说明为准."
doc_306: .asciz "**标准库 `json.loads` 的用法**\n\n把已有的 JSON 文本或字节解析成 Python 对象.\n\n同名的项目定义以其自身说明为准."
doc_307: .asciz "**标准库 `json.dump` 的用法**\n\n把 Python 对象转换为 JSON 并写入文件或文件式对象.\n\n同名的项目定义以其自身说明为准."
doc_308: .asciz "**标准库 `json.dumps` 的用法**\n\n把 Python 对象转换成 JSON 字符串.\n\n同名的项目定义以其自身说明为准."
doc_309: .asciz "**标准库 `math.ceil` 的用法**\n\n返回大于或等于给定值的最小整数, 即向上取整.\n\n同名的项目定义以其自身说明为准."
doc_310: .asciz "**标准库 `math.floor` 的用法**\n\n返回小于或等于给定值的最大整数, 即向下取整.\n\n同名的项目定义以其自身说明为准."
doc_311: .asciz "**标准库 `math.isclose` 的用法**\n\n按给定容差检查两个数值是否足够接近.\n\n同名的项目定义以其自身说明为准."
doc_312: .asciz "**标准库 `math.pi` 的用法**\n\n圆周率 `π` 的浮点数近似值.\n\n同名的项目定义以其自身说明为准."
doc_313: .asciz "**标准库 `math.sqrt` 的用法**\n\n计算一个非负数的平方根.\n\n同名的项目定义以其自身说明为准."
doc_314: .asciz "**标准库 `os.environ` 的用法**\n\n用类似字典的方式读取或修改当前进程的环境变量.\n\n同名的项目定义以其自身说明为准."
doc_315: .asciz "**标准库 `os.getcwd` 的用法**\n\n返回进程的当前工作目录.\n\n同名的项目定义以其自身说明为准."
doc_316: .asciz "**标准库 `os.getenv` 的用法**\n\n按名称读取环境变量. 没有该变量时返回默认值.\n\n同名的项目定义以其自身说明为准."
doc_317: .asciz "**标准库 `pathlib.Path` 的用法**\n\n创建路径对象, 可通过它查找路径信息或读写文件.\n\n同名的项目定义以其自身说明为准."
doc_318: .asciz "**标准库 `random.choice` 的用法**\n\n从非空序列中随机挑选一个元素.\n\n同名的项目定义以其自身说明为准."
doc_319: .asciz "**标准库 `random.randint` 的用法**\n\n随机返回指定范围内的整数, 包含两个端点.\n\n同名的项目定义以其自身说明为准."
doc_320: .asciz "**标准库 `random.sample` 的用法**\n\n从输入序列中不放回地选取指定数量的元素.\n\n同名的项目定义以其自身说明为准."
doc_321: .asciz "**标准库 `re.compile` 的用法**\n\n把正则表达式编译为可重复使用的匹配对象.\n\n同名的项目定义以其自身说明为准."
doc_322: .asciz "**标准库 `re.fullmatch` 的用法**\n\n检查整个字符串是否符合正则表达式. 匹配成功时返回匹配对象.\n\n同名的项目定义以其自身说明为准."
doc_323: .asciz "**标准库 `re.search` 的用法**\n\n在字符串中查找第一个符合正则表达式的位置.\n\n同名的项目定义以其自身说明为准."
doc_324: .asciz "**标准库 `re.sub` 的用法**\n\n用指定内容替换匹配正则表达式的部分.\n\n同名的项目定义以其自身说明为准."
doc_325: .asciz "**标准库 `statistics.mean` 的用法**\n\n计算算术平均数, 即数据总和除以数据项数.\n\n同名的项目定义以其自身说明为准."
doc_326: .asciz "**标准库 `statistics.median` 的用法**\n\n计算中位数. 数据有偶数项时, 取中间两项的平均值.\n\n同名的项目定义以其自身说明为准."
doc_327: .asciz "**标准库 `statistics.stdev` 的用法**\n\n计算样本标准差, 衡量数据围绕平均值的分散程度.\n\n同名的项目定义以其自身说明为准."
doc_328: .asciz "**标准库 `sys.argv` 的用法**\n\n保存命令行传给程序的参数. 第 0 项通常是脚本名或启动命令对应的值.\n\n同名的项目定义以其自身说明为准."
doc_329: .asciz "**标准库 `sys.exit` 的用法**\n\n引发 `SystemExit`, 通常用于退出程序并给调用者返回状态.\n\n同名的项目定义以其自身说明为准."
doc_330: .asciz "**标准库 `time.perf_counter` 的用法**\n\n读取适合用来测量短时运行耗时的计时器, 常取两次读数的差.\n\n同名的项目定义以其自身说明为准."
doc_331: .asciz "**标准库 `time.sleep` 的用法**\n\n让当前线程暂停指定秒数.\n\n同名的项目定义以其自身说明为准."
doc_332: .asciz "**标准库 `time.time` 的用法**\n\n返回自 Unix 时间原点起经过的秒数.\n\n同名的项目定义以其自身说明为准."
doc_333: .asciz "**标准库 `typing.Any` 的用法**\n\n类型注解中的任意类型, 用于表示类型检查不限制这个值的类型.\n\n同名的项目定义以其自身说明为准."

# VS Code CompletionItemKind 0–26. These are presentation-only labels.
doc_334: .asciz "$(symbol-text) 文本 "
doc_335: .asciz "$(symbol-method) 方法 "
doc_336: .asciz "$(symbol-function) 函数 "
doc_337: .asciz "$(symbol-constructor) 构造器 "
doc_338: .asciz "$(symbol-field) 字段 "
doc_339: .asciz "$(symbol-variable) 变量 "
doc_340: .asciz "$(symbol-class) 类 "
doc_341: .asciz "$(symbol-interface) 接口 "
doc_342: .asciz "$(symbol-module) 模块 "
doc_343: .asciz "$(symbol-property) 属性 "
doc_344: .asciz "$(symbol-unit) 单位 "
doc_345: .asciz "$(symbol-value) 值 "
doc_346: .asciz "$(symbol-enum) 枚举 "
doc_347: .asciz "$(symbol-keyword) 关键字 "
doc_348: .asciz "$(symbol-snippet) 代码片段 "
doc_349: .asciz "$(symbol-color) 颜色 "
doc_350: .asciz "$(symbol-file) 文件 "
doc_351: .asciz "$(symbol-reference) 引用 "
doc_352: .asciz "$(symbol-folder) 文件夹 "
doc_353: .asciz "$(symbol-enum-member) 枚举成员 "
doc_354: .asciz "$(symbol-constant) 常量 "
doc_355: .asciz "$(symbol-struct) 结构 "
doc_356: .asciz "$(symbol-event) 事件 "
doc_357: .asciz "$(symbol-operator) 运算符 "
doc_358: .asciz "$(symbol-type-parameter) 类型参数 "
doc_359: .asciz "$(account) 用户 "
doc_360: .asciz "$(issues) 问题 "

name_0: .asciz "math.floor"
name_1: .asciz "frozenset"
name_2: .asciz "rstrip"
name_3: .asciz "lstrip"
name_4: .asciz "bytes"
name_5: .asciz "True"
name_6: .asciz "if"
name_7: .asciz "OSError"
name_8: .asciz "ImportWarning"
name_9: .asciz "partition"
name_10: .asciz "encode"
name_11: .asciz "reverse"
name_12: .asciz "statistics"
name_13: .asciz "csv.writer"
name_14: .asciz "try"
name_15: .asciz "async"
name_16: .asciz "NameError"
name_17: .asciz "eval"
name_18: .asciz "itertools.product"
name_19: .asciz "re.fullmatch"
name_28: .asciz "bytearray"
name_34: .asciz "clear"
name_39: .asciz "readline"
name_40: .asciz "insert"
name_42: .asciz "SystemError"
name_44: .asciz "NotImplementedError"
name_49: .asciz "io"
name_52: .asciz "functools.lru_cache"
name_55: .asciz "datetime.datetime"
name_59: .asciz "FileExistsError"
name_60: .asciz "abs"
name_61: .asciz "round"
name_62: .asciz "values"
name_63: .asciz "ResourceWarning"
name_64: .asciz "readlines"
name_66: .asciz "ConnectionResetError"
name_67: .asciz "difference"
name_68: .asciz "continue"
name_69: .asciz "EOFError"
name_70: .asciz "copy"
name_71: .asciz "upper"
name_72: .asciz "itertools"
name_73: .asciz "oct"
name_74: .asciz "del"
name_75: .asciz "PythonFinalizationError"
name_76: .asciz "json"
name_77: .asciz "any"
name_78: .asciz "io.StringIO"
name_79: .asciz "typing.Any"
name_81: .asciz "slice"
name_86: .asciz "Exception"
name_88: .asciz "BlockingIOError"
name_89: .asciz "TypeError"
name_90: .asciz "staticmethod"
name_91: .asciz "datetime.timedelta"
name_92: .asciz "exec"
name_94: .asciz "int"
name_95: .asciz "csv"
name_96: .asciz "datetime.date"
name_98: .asciz "random"
name_101: .asciz "pathlib"
name_103: .asciz "iter"
name_105: .asciz "with"
name_106: .asciz "statistics.median"
name_112: .asciz "isalnum"
name_115: .asciz "OverflowError"
name_116: .asciz "rsplit"
name_117: .asciz "from"
name_118: .asciz "IOError"
name_119: .asciz "RecursionError"
name_120: .asciz "filter"
name_121: .asciz "classmethod"
name_122: .asciz "NotADirectoryError"
name_123: .asciz "assert"
name_124: .asciz "join"
name_125: .asciz "rpartition"
name_126: .asciz "FileNotFoundError"
name_127: .asciz "issubclass"
name_128: .asciz "update"
name_129: .asciz "list"
name_130: .asciz "add"
name_136: .asciz "print"
name_137: .asciz "ExceptionGroup"
name_138: .asciz "not"
name_140: .asciz "def"
name_141: .asciz "as"
name_143: .asciz "Warning"
name_144: .asciz "io.BytesIO"
name_149: .asciz "statistics.mean"
name_154: .asciz "GeneratorExit"
name_155: .asciz "math.ceil"
name_156: .asciz "UnicodeEncodeError"
name_157: .asciz "flush"
name_158: .asciz "in"
name_159: .asciz "popitem"
name_160: .asciz "math.isclose"
name_161: .asciz "locals"
name_162: .asciz "ImportError"
name_163: .asciz "ZeroDivisionError"
name_164: .asciz "itertools.chain"
name_165: .asciz "ArithmeticError"
name_166: .asciz "and"
name_167: .asciz "UnicodeError"
name_168: .asciz "sum"
name_169: .asciz "sys.argv"
name_174: .asciz "global"
name_175: .asciz "yield"
name_176: .asciz "StopAsyncIteration"
name_177: .asciz "case"
name_178: .asciz "ascii"
name_179: .asciz "reversed"
name_181: .asciz "InterruptedError"
name_182: .asciz "UnboundLocalError"
name_183: .asciz "complex"
name_186: .asciz "object"
name_187: .asciz "lower"
name_190: .asciz "UserWarning"
name_191: .asciz "AssertionError"
name_192: .asciz "bin"
name_195: .asciz "elif"
name_196: .asciz "replace"
name_200: .asciz "property"
name_201: .asciz "open"
name_204: .asciz "WindowsError"
name_205: .asciz "keys"
name_206: .asciz "while"
name_207: .asciz "lazy"
name_208: .asciz "TimeoutError"
name_209: .asciz "getattr"
name_210: .asciz "range"
name_211: .asciz "strip"
name_212: .asciz "import"
name_213: .asciz "ChildProcessError"
name_214: .asciz "IndentationError"
name_215: .asciz "pow"
name_216: .asciz "MemoryError"
name_217: .asciz "callable"
name_218: .asciz "sort"
name_219: .asciz "json.load"
name_220: .asciz "re.compile"
name_221: .asciz "time.time"
name_222: .asciz "SyntaxWarning"
name_224: .asciz "id"
name_225: .asciz "__import__"
name_226: .asciz "append"
name_227: .asciz "removeprefix"
name_228: .asciz "functools.partial"
name_229: .asciz "os.getenv"
name_234: .asciz "rfind"
name_238: .asciz "breakpoint"
name_244: .asciz "setdefault"
name_245: .asciz "union"
name_252: .asciz "ReferenceError"
name_253: .asciz "divmod"
name_254: .asciz "startswith"
name_256: .asciz "UnicodeTranslateError"
name_259: .asciz "set"
name_261: .asciz "enumerate"
name_263: .asciz "KeyboardInterrupt"
name_265: .asciz "title"
name_266: .asciz "pathlib.Path"
name_267: .asciz "statistics.stdev"
name_268: .asciz "len"
name_272: .asciz "os.environ"
name_276: .asciz "SyntaxError"
name_277: .asciz "is"
name_278: .asciz "sys"
name_279: .asciz "os"
name_280: .asciz "pass"
name_281: .asciz "max"
name_284: .asciz "EnvironmentError"
name_287: .asciz "AttributeError"
name_290: .asciz "isinstance"
name_291: .asciz "raise"
name_292: .asciz "removesuffix"
name_293: .asciz "close"
name_294: .asciz "isdigit"
name_296: .asciz "sorted"
name_298: .asciz "ConnectionAbortedError"
name_302: .asciz "random.sample"
name_303: .asciz "random.choice"
name_305: .asciz "tuple"
name_306: .asciz "functools.cache"
name_307: .asciz "IndexError"
name_308: .asciz "os.getcwd"
name_313: .asciz "dict"
name_314: .asciz "KeyError"
name_316: .asciz "EncodingWarning"
name_317: .asciz "bool"
name_321: .asciz "time.sleep"
name_324: .asciz "PermissionError"
name_326: .asciz "typing"
name_329: .asciz "extend"
name_330: .asciz "ProcessLookupError"
name_331: .asciz "hex"
name_332: .asciz "UnicodeWarning"
name_333: .asciz "type"
name_335: .asciz "DeprecationWarning"
name_336: .asciz "decode"
name_337: .asciz "re"
name_338: .asciz "format"
name_342: .asciz "repr"
name_343: .asciz "min"
name_344: .asciz "BytesWarning"
name_345: .asciz "get"
name_346: .asciz "TabError"
name_347: .asciz "find"
name_348: .asciz "hasattr"
name_349: .asciz "ConnectionError"
name_350: .asciz "PendingDeprecationWarning"
name_351: .asciz "write"
name_357: .asciz "anext"
name_358: .asciz "casefold"
name_359: .asciz "ConnectionRefusedError"
name_360: .asciz "functools"
name_362: .asciz "FutureWarning"
name_363: .asciz "BrokenPipeError"
name_364: .asciz "StopIteration"
name_365: .asciz "RuntimeWarning"
name_366: .asciz "_"
name_367: .asciz "csv.DictReader"
name_368: .asciz "math.pi"
name_370: .asciz "swapcase"
name_372: .asciz "chr"
name_373: .asciz "collections.deque"
name_376: .asciz "break"
name_377: .asciz "sys.exit"
name_379: .asciz "input"
name_380: .asciz "setattr"
name_381: .asciz "isalpha"
name_385: .asciz "discard"
name_387: .asciz "BufferError"
name_388: .asciz "or"
name_389: .asciz "float"
name_394: .asciz "aiter"
name_395: .asciz "time.perf_counter"
name_396: .asciz "csv.reader"
name_397: .asciz "await"
name_399: .asciz "memoryview"
name_400: .asciz "for"
name_401: .asciz "str"
name_402: .asciz "items"
name_403: .asciz "datetime"
name_404: .asciz "dir"
name_405: .asciz "math"
name_406: .asciz "match"
name_407: .asciz "math.sqrt"
name_414: .asciz "compile"
name_416: .asciz "ord"
name_418: .asciz "tell"
name_419: .asciz "endswith"
name_422: .asciz "json.dumps"
name_424: .asciz "finally"
name_425: .asciz "re.sub"
name_427: .asciz "index"
name_428: .asciz "collections.Counter"
name_429: .asciz "random.randint"
name_433: .asciz "map"
name_434: .asciz "seek"
name_435: .asciz "RuntimeError"
name_436: .asciz "UnicodeDecodeError"
name_437: .asciz "zip"
name_438: .asciz "isspace"
name_439: .asciz "IsADirectoryError"
name_440: .asciz "vars"
name_441: .asciz "delattr"
name_444: .asciz "isdecimal"
name_447: .asciz "return"
name_452: .asciz "all"
name_453: .asciz "read"
name_454: .asciz "collections"
name_455: .asciz "nonlocal"
name_456: .asciz "intersection"
name_459: .asciz "FloatingPointError"
name_460: .asciz "SystemExit"
name_461: .asciz "ImportCycleError"
name_462: .asciz "itertools.islice"
name_464: .asciz "pop"
name_465: .asciz "hash"
name_466: .asciz "re.search"
name_467: .asciz "LookupError"
name_468: .asciz "super"
name_471: .asciz "writelines"
name_473: .asciz "BaseException"
name_483: .asciz "split"
name_484: .asciz "capitalize"
name_485: .asciz "time"
name_487: .asciz "globals"
name_488: .asciz "ModuleNotFoundError"
name_489: .asciz "next"
name_490: .asciz "lambda"
name_492: .asciz "ValueError"
name_494: .asciz "splitlines"
name_496: .asciz "else"
name_497: .asciz "except"
name_498: .asciz "BaseExceptionGroup"
name_499: .asciz "json.dump"
name_500: .asciz "count"
name_501: .asciz "json.loads"
name_504: .asciz "False"
name_506: .asciz "help"
name_507: .asciz "None"
name_509: .asciz "remove"
name_511: .asciz "class"

.balign 4
.global document_table
document_table:
    .long 0
    .long doc_1 - catalog_strings
    .long doc_2 - catalog_strings
    .long doc_3 - catalog_strings
    .long doc_4 - catalog_strings
    .long doc_5 - catalog_strings
    .long doc_6 - catalog_strings
    .long doc_7 - catalog_strings
    .long doc_8 - catalog_strings
    .long doc_9 - catalog_strings
    .long doc_10 - catalog_strings
    .long doc_11 - catalog_strings
    .long doc_12 - catalog_strings
    .long doc_13 - catalog_strings
    .long doc_14 - catalog_strings
    .long doc_15 - catalog_strings
    .long doc_16 - catalog_strings
    .long doc_17 - catalog_strings
    .long doc_18 - catalog_strings
    .long doc_19 - catalog_strings
    .long doc_20 - catalog_strings
    .long doc_21 - catalog_strings
    .long doc_22 - catalog_strings
    .long doc_23 - catalog_strings
    .long doc_24 - catalog_strings
    .long doc_25 - catalog_strings
    .long doc_26 - catalog_strings
    .long doc_27 - catalog_strings
    .long doc_28 - catalog_strings
    .long doc_29 - catalog_strings
    .long doc_30 - catalog_strings
    .long doc_31 - catalog_strings
    .long doc_32 - catalog_strings
    .long doc_33 - catalog_strings
    .long doc_34 - catalog_strings
    .long doc_35 - catalog_strings
    .long doc_36 - catalog_strings
    .long doc_37 - catalog_strings
    .long doc_38 - catalog_strings
    .long doc_39 - catalog_strings
    .long doc_40 - catalog_strings
    .long doc_41 - catalog_strings
    .long doc_42 - catalog_strings
    .long doc_43 - catalog_strings
    .long doc_44 - catalog_strings
    .long doc_45 - catalog_strings
    .long doc_46 - catalog_strings
    .long doc_47 - catalog_strings
    .long doc_48 - catalog_strings
    .long doc_49 - catalog_strings
    .long doc_50 - catalog_strings
    .long doc_51 - catalog_strings
    .long doc_52 - catalog_strings
    .long doc_53 - catalog_strings
    .long doc_54 - catalog_strings
    .long doc_55 - catalog_strings
    .long doc_56 - catalog_strings
    .long doc_57 - catalog_strings
    .long doc_58 - catalog_strings
    .long doc_59 - catalog_strings
    .long doc_60 - catalog_strings
    .long doc_61 - catalog_strings
    .long doc_62 - catalog_strings
    .long doc_63 - catalog_strings
    .long doc_64 - catalog_strings
    .long doc_65 - catalog_strings
    .long doc_66 - catalog_strings
    .long doc_67 - catalog_strings
    .long doc_68 - catalog_strings
    .long doc_69 - catalog_strings
    .long doc_70 - catalog_strings
    .long doc_71 - catalog_strings
    .long doc_72 - catalog_strings
    .long doc_73 - catalog_strings
    .long doc_74 - catalog_strings
    .long doc_75 - catalog_strings
    .long doc_76 - catalog_strings
    .long doc_77 - catalog_strings
    .long doc_78 - catalog_strings
    .long doc_79 - catalog_strings
    .long doc_80 - catalog_strings
    .long doc_81 - catalog_strings
    .long doc_82 - catalog_strings
    .long doc_83 - catalog_strings
    .long doc_84 - catalog_strings
    .long doc_85 - catalog_strings
    .long doc_86 - catalog_strings
    .long doc_87 - catalog_strings
    .long doc_88 - catalog_strings
    .long doc_89 - catalog_strings
    .long doc_90 - catalog_strings
    .long doc_91 - catalog_strings
    .long doc_92 - catalog_strings
    .long doc_93 - catalog_strings
    .long doc_94 - catalog_strings
    .long doc_95 - catalog_strings
    .long doc_96 - catalog_strings
    .long doc_97 - catalog_strings
    .long doc_98 - catalog_strings
    .long doc_99 - catalog_strings
    .long doc_100 - catalog_strings
    .long doc_101 - catalog_strings
    .long doc_102 - catalog_strings
    .long doc_103 - catalog_strings
    .long doc_104 - catalog_strings
    .long doc_105 - catalog_strings
    .long doc_106 - catalog_strings
    .long doc_107 - catalog_strings
    .long doc_108 - catalog_strings
    .long doc_109 - catalog_strings
    .long doc_110 - catalog_strings
    .long doc_111 - catalog_strings
    .long doc_112 - catalog_strings
    .long doc_113 - catalog_strings
    .long doc_114 - catalog_strings
    .long doc_115 - catalog_strings
    .long doc_116 - catalog_strings
    .long doc_117 - catalog_strings
    .long doc_118 - catalog_strings
    .long doc_119 - catalog_strings
    .long doc_120 - catalog_strings
    .long doc_121 - catalog_strings
    .long doc_122 - catalog_strings
    .long doc_123 - catalog_strings
    .long doc_124 - catalog_strings
    .long doc_125 - catalog_strings
    .long doc_126 - catalog_strings
    .long doc_127 - catalog_strings
    .long doc_128 - catalog_strings
    .long doc_129 - catalog_strings
    .long doc_130 - catalog_strings
    .long doc_131 - catalog_strings
    .long doc_132 - catalog_strings
    .long doc_133 - catalog_strings
    .long doc_134 - catalog_strings
    .long doc_135 - catalog_strings
    .long doc_136 - catalog_strings
    .long doc_137 - catalog_strings
    .long doc_138 - catalog_strings
    .long doc_139 - catalog_strings
    .long doc_140 - catalog_strings
    .long doc_141 - catalog_strings
    .long doc_142 - catalog_strings
    .long doc_143 - catalog_strings
    .long doc_144 - catalog_strings
    .long doc_145 - catalog_strings
    .long doc_146 - catalog_strings
    .long doc_147 - catalog_strings
    .long doc_148 - catalog_strings
    .long doc_149 - catalog_strings
    .long doc_150 - catalog_strings
    .long doc_151 - catalog_strings
    .long doc_152 - catalog_strings
    .long doc_153 - catalog_strings
    .long doc_154 - catalog_strings
    .long doc_155 - catalog_strings
    .long doc_156 - catalog_strings
    .long doc_157 - catalog_strings
    .long doc_158 - catalog_strings
    .long doc_159 - catalog_strings
    .long doc_160 - catalog_strings
    .long doc_161 - catalog_strings
    .long doc_162 - catalog_strings
    .long doc_163 - catalog_strings
    .long doc_164 - catalog_strings
    .long doc_165 - catalog_strings
    .long doc_166 - catalog_strings
    .long doc_167 - catalog_strings
    .long doc_168 - catalog_strings
    .long doc_169 - catalog_strings
    .long doc_170 - catalog_strings
    .long doc_171 - catalog_strings
    .long doc_172 - catalog_strings
    .long doc_173 - catalog_strings
    .long doc_174 - catalog_strings
    .long doc_175 - catalog_strings
    .long doc_176 - catalog_strings
    .long doc_177 - catalog_strings
    .long doc_178 - catalog_strings
    .long doc_179 - catalog_strings
    .long doc_180 - catalog_strings
    .long doc_181 - catalog_strings
    .long doc_182 - catalog_strings
    .long doc_183 - catalog_strings
    .long doc_184 - catalog_strings
    .long doc_185 - catalog_strings
    .long doc_186 - catalog_strings
    .long doc_187 - catalog_strings
    .long doc_188 - catalog_strings
    .long doc_189 - catalog_strings
    .long doc_190 - catalog_strings
    .long doc_191 - catalog_strings
    .long doc_192 - catalog_strings
    .long doc_193 - catalog_strings
    .long doc_194 - catalog_strings
    .long doc_195 - catalog_strings
    .long doc_196 - catalog_strings
    .long doc_197 - catalog_strings
    .long doc_198 - catalog_strings
    .long doc_199 - catalog_strings
    .long doc_200 - catalog_strings
    .long doc_201 - catalog_strings
    .long doc_202 - catalog_strings
    .long doc_203 - catalog_strings
    .long doc_204 - catalog_strings
    .long doc_205 - catalog_strings
    .long doc_206 - catalog_strings
    .long doc_207 - catalog_strings
    .long doc_208 - catalog_strings
    .long doc_209 - catalog_strings
    .long doc_210 - catalog_strings
    .long doc_211 - catalog_strings
    .long doc_212 - catalog_strings
    .long doc_213 - catalog_strings
    .long doc_214 - catalog_strings
    .long doc_215 - catalog_strings
    .long doc_216 - catalog_strings
    .long doc_217 - catalog_strings
    .long doc_218 - catalog_strings
    .long doc_219 - catalog_strings
    .long doc_220 - catalog_strings
    .long doc_221 - catalog_strings
    .long doc_222 - catalog_strings
    .long doc_223 - catalog_strings
    .long doc_224 - catalog_strings
    .long doc_225 - catalog_strings
    .long doc_226 - catalog_strings
    .long doc_227 - catalog_strings
    .long doc_228 - catalog_strings
    .long doc_229 - catalog_strings
    .long doc_230 - catalog_strings
    .long doc_231 - catalog_strings
    .long doc_232 - catalog_strings
    .long doc_233 - catalog_strings
    .long doc_234 - catalog_strings
    .long doc_235 - catalog_strings
    .long doc_236 - catalog_strings
    .long doc_237 - catalog_strings
    .long doc_238 - catalog_strings
    .long doc_239 - catalog_strings
    .long doc_240 - catalog_strings
    .long doc_241 - catalog_strings
    .long doc_242 - catalog_strings
    .long doc_243 - catalog_strings
    .long doc_244 - catalog_strings
    .long doc_245 - catalog_strings
    .long doc_246 - catalog_strings
    .long doc_247 - catalog_strings
    .long doc_248 - catalog_strings
    .long doc_249 - catalog_strings
    .long doc_250 - catalog_strings
    .long doc_251 - catalog_strings
    .long doc_252 - catalog_strings
    .long doc_253 - catalog_strings
    .long doc_254 - catalog_strings
    .long doc_255 - catalog_strings
    .long doc_256 - catalog_strings
    .long doc_257 - catalog_strings
    .long doc_258 - catalog_strings
    .long doc_259 - catalog_strings
    .long doc_260 - catalog_strings
    .long doc_261 - catalog_strings
    .long doc_262 - catalog_strings
    .long doc_263 - catalog_strings
    .long doc_264 - catalog_strings
    .long doc_265 - catalog_strings
    .long doc_266 - catalog_strings
    .long doc_267 - catalog_strings
    .long doc_268 - catalog_strings
    .long doc_269 - catalog_strings
    .long doc_270 - catalog_strings
    .long doc_271 - catalog_strings
    .long doc_272 - catalog_strings
    .long doc_273 - catalog_strings
    .long doc_274 - catalog_strings
    .long doc_275 - catalog_strings
    .long doc_276 - catalog_strings
    .long doc_277 - catalog_strings
    .long doc_278 - catalog_strings
    .long doc_279 - catalog_strings
    .long doc_280 - catalog_strings
    .long doc_281 - catalog_strings
    .long doc_282 - catalog_strings
    .long doc_283 - catalog_strings
    .long doc_284 - catalog_strings
    .long doc_285 - catalog_strings
    .long doc_286 - catalog_strings
    .long doc_287 - catalog_strings
    .long doc_288 - catalog_strings
    .long doc_289 - catalog_strings
    .long doc_290 - catalog_strings
    .long doc_291 - catalog_strings
    .long doc_292 - catalog_strings
    .long doc_293 - catalog_strings
    .long doc_294 - catalog_strings
    .long doc_295 - catalog_strings
    .long doc_296 - catalog_strings
    .long doc_297 - catalog_strings
    .long doc_298 - catalog_strings
    .long doc_299 - catalog_strings
    .long doc_300 - catalog_strings
    .long doc_301 - catalog_strings
    .long doc_302 - catalog_strings
    .long doc_303 - catalog_strings
    .long doc_304 - catalog_strings
    .long doc_305 - catalog_strings
    .long doc_306 - catalog_strings
    .long doc_307 - catalog_strings
    .long doc_308 - catalog_strings
    .long doc_309 - catalog_strings
    .long doc_310 - catalog_strings
    .long doc_311 - catalog_strings
    .long doc_312 - catalog_strings
    .long doc_313 - catalog_strings
    .long doc_314 - catalog_strings
    .long doc_315 - catalog_strings
    .long doc_316 - catalog_strings
    .long doc_317 - catalog_strings
    .long doc_318 - catalog_strings
    .long doc_319 - catalog_strings
    .long doc_320 - catalog_strings
    .long doc_321 - catalog_strings
    .long doc_322 - catalog_strings
    .long doc_323 - catalog_strings
    .long doc_324 - catalog_strings
    .long doc_325 - catalog_strings
    .long doc_326 - catalog_strings
    .long doc_327 - catalog_strings
    .long doc_328 - catalog_strings
    .long doc_329 - catalog_strings
    .long doc_330 - catalog_strings
    .long doc_331 - catalog_strings
    .long doc_332 - catalog_strings
    .long doc_333 - catalog_strings
.global category_table
category_table:
    .long doc_334 - catalog_strings
    .long doc_335 - catalog_strings
    .long doc_336 - catalog_strings
    .long doc_337 - catalog_strings
    .long doc_338 - catalog_strings
    .long doc_339 - catalog_strings
    .long doc_340 - catalog_strings
    .long doc_341 - catalog_strings
    .long doc_342 - catalog_strings
    .long doc_343 - catalog_strings
    .long doc_344 - catalog_strings
    .long doc_345 - catalog_strings
    .long doc_346 - catalog_strings
    .long doc_347 - catalog_strings
    .long doc_348 - catalog_strings
    .long doc_349 - catalog_strings
    .long doc_350 - catalog_strings
    .long doc_351 - catalog_strings
    .long doc_352 - catalog_strings
    .long doc_353 - catalog_strings
    .long doc_354 - catalog_strings
    .long doc_355 - catalog_strings
    .long doc_356 - catalog_strings
    .long doc_357 - catalog_strings
    .long doc_358 - catalog_strings
    .long doc_359 - catalog_strings
    .long doc_360 - catalog_strings

.balign 4
catalog_table:
    .long 0x42243dff, name_0 - catalog_strings
    .word 10, 0, 0, 0, 0, 310 # math.floor
    .long 0xda31cc01, name_1 - catalog_strings
    .word 9, 0, 146, 0, 0, 0 # frozenset
    .long 0x4ce61c01, name_2 - catalog_strings
    .word 6, 0, 0, 212, 0, 0 # rstrip
    .long 0x1b112c03, name_3 - catalog_strings
    .word 6, 0, 0, 211, 0, 0 # lstrip
    .long 0x65b1d004, name_4 - catalog_strings
    .word 5, 0, 148, 0, 0, 0 # bytes
    .long 0xcdde5e05, name_5 - catalog_strings
    .word 4, 31, 0, 0, 0, 0 # True
    .long 0x39386e06, name_6 - catalog_strings
    .word 2, 49, 0, 0, 0, 0 # if
    .long 0x06478207, name_7 - catalog_strings
    .word 7, 0, 86, 0, 0, 0 # OSError
    .long 0x64f39608, name_8 - catalog_strings
    .word 13, 0, 106, 0, 0, 0 # ImportWarning
    .long 0xd9095409, name_9 - catalog_strings
    .word 9, 0, 0, 233, 0, 0 # partition
    .long 0x9e010407, name_10 - catalog_strings
    .word 6, 0, 0, 240, 0, 0 # encode
    .long 0x21506c05, name_11 - catalog_strings
    .word 7, 0, 0, 255, 0, 0 # reverse
    .long 0xcd3d6c0a, name_12 - catalog_strings
    .word 10, 0, 0, 0, 285, 0 # statistics
    .long 0x1c0f720c, name_13 - catalog_strings
    .word 10, 0, 0, 0, 0, 293 # csv.writer
    .long 0xac1db00e, name_14 - catalog_strings
    .word 3, 60, 0, 0, 0, 0 # try
    .long 0xa1f7ca0f, name_15 - catalog_strings
    .word 5, 35, 0, 0, 0, 0 # async
    .long 0xd7136c10, name_16 - catalog_strings
    .word 9, 0, 85, 0, 0, 0 # NameError
    .long 0x08d22e0f, name_17 - catalog_strings
    .word 4, 0, 180, 0, 0, 0 # eval
    .long 0x663b3807, name_18 - catalog_strings
    .word 17, 0, 0, 0, 0, 303 # itertools.product
    .long 0x5d4be604, name_19 - catalog_strings
    .word 12, 0, 0, 0, 0, 322 # re.fullmatch
    .zero 160
    .long 0x18ffe61c, name_28 - catalog_strings
    .word 9, 0, 149, 0, 0, 0 # bytearray
    .zero 100
    .long 0x5c6e1222, name_34 - catalog_strings
    .word 5, 0, 0, 252, 0, 0 # clear
    .zero 80
    .long 0x48487c27, name_39 - catalog_strings
    .word 8, 0, 0, 265, 0, 0 # readline
    .long 0xc6a39628, name_40 - catalog_strings
    .word 6, 0, 0, 249, 0, 0 # insert
    .zero 20
    .long 0xc5a58a2a, name_42 - catalog_strings
    .word 11, 0, 95, 0, 0, 0 # SystemError
    .zero 20
    .long 0xf969442c, name_44 - catalog_strings
    .word 19, 0, 128, 0, 0, 0 # NotImplementedError
    .zero 80
    .long 0x42387c31, name_49 - catalog_strings
    .word 2, 0, 0, 0, 277, 0 # io
    .zero 40
    .long 0xd01d2434, name_52 - catalog_strings
    .word 19, 0, 0, 0, 0, 298 # functools.lru_cache
    .zero 40
    .long 0x73d85837, name_55 - catalog_strings
    .word 17, 0, 0, 0, 0, 295 # datetime.datetime
    .zero 60
    .long 0x30025a3b, name_59 - catalog_strings
    .word 15, 0, 116, 0, 0, 0 # FileExistsError
    .long 0x2a48023b, name_60 - catalog_strings
    .word 3, 0, 166, 0, 0, 0 # abs
    .long 0x4f0be23b, name_61 - catalog_strings
    .word 5, 0, 202, 0, 0, 0 # round
    .long 0x34474c3b, name_62 - catalog_strings
    .word 6, 0, 0, 228, 0, 0 # values
    .long 0x69d2b83f, name_63 - catalog_strings
    .word 15, 0, 108, 0, 0, 0 # ResourceWarning
    .long 0x1e1bb83c, name_64 - catalog_strings
    .word 9, 0, 0, 266, 0, 0 # readlines
    .zero 20
    .long 0x6293d442, name_66 - catalog_strings
    .word 20, 0, 136, 0, 0, 0 # ConnectionResetError
    .long 0xea8f6e42, name_67 - catalog_strings
    .word 10, 0, 0, 263, 0, 0 # difference
    .long 0xb1727e44, name_68 - catalog_strings
    .word 8, 39, 0, 0, 0, 0 # continue
    .long 0x1c4d2445, name_69 - catalog_strings
    .word 8, 0, 80, 0, 0, 0 # EOFError
    .long 0xe562ea44, name_70 - catalog_strings
    .word 4, 0, 0, 253, 0, 0 # copy
    .long 0x0a8c6a47, name_71 - catalog_strings
    .word 5, 0, 0, 220, 0, 0 # upper
    .long 0xd10fb846, name_72 - catalog_strings
    .word 9, 0, 0, 0, 278, 0 # itertools
    .long 0xaf475c49, name_73 - catalog_strings
    .word 3, 0, 197, 0, 0, 0 # oct
    .long 0xcf598e4a, name_74 - catalog_strings
    .word 3, 41, 0, 0, 0, 0 # del
    .long 0x5384f84b, name_75 - catalog_strings
    .word 23, 0, 129, 0, 0, 0 # PythonFinalizationError
    .long 0x36a1a243, name_76 - catalog_strings
    .word 4, 0, 0, 0, 279, 0 # json
    .long 0x2c29f04d, name_77 - catalog_strings
    .word 3, 0, 168, 0, 0, 0 # any
    .long 0xc49dd24c, name_78 - catalog_strings
    .word 11, 0, 0, 0, 0, 300 # io.StringIO
    .long 0xe28f8a42, name_79 - catalog_strings
    .word 10, 0, 0, 0, 0, 333 # typing.Any
    .zero 20
    .long 0x6789b051, name_81 - catalog_strings
    .word 5, 0, 161, 0, 0, 0 # slice
    .zero 80
    .long 0x91fb7a56, name_86 - catalog_strings
    .word 9, 0, 71, 0, 0, 0 # Exception
    .zero 20
    .long 0x580e5858, name_88 - catalog_strings
    .word 15, 0, 113, 0, 0, 0 # BlockingIOError
    .long 0x152c8259, name_89 - catalog_strings
    .word 9, 0, 96, 0, 0, 0 # TypeError
    .long 0x5093fe5a, name_90 - catalog_strings
    .word 12, 0, 164, 0, 0, 0 # staticmethod
    .long 0x6ffae85b, name_91 - catalog_strings
    .word 18, 0, 0, 0, 0, 296 # datetime.timedelta
    .long 0xdf0b4a5c, name_92 - catalog_strings
    .word 4, 0, 181, 0, 0, 0 # exec
    .zero 20
    .long 0x95e97e5e, name_94 - catalog_strings
    .word 3, 0, 151, 0, 0, 0 # int
    .long 0xf847265f, name_95 - catalog_strings
    .word 3, 0, 0, 0, 274, 0 # csv
    .long 0x6b906e5e, name_96 - catalog_strings
    .word 13, 0, 0, 0, 0, 294 # datetime.date
    .zero 20
    .long 0x144f0c62, name_98 - catalog_strings
    .word 6, 0, 0, 0, 283, 0 # random
    .zero 40
    .long 0x51d35c65, name_101 - catalog_strings
    .word 7, 0, 0, 0, 282, 0 # pathlib
    .zero 20
    .long 0xba385e67, name_103 - catalog_strings
    .word 4, 0, 192, 0, 0, 0 # iter
    .zero 20
    .long 0x0c4afe69, name_105 - catalog_strings
    .word 4, 62, 0, 0, 0, 0 # with
    .long 0xde59106a, name_106 - catalog_strings
    .word 17, 0, 0, 0, 0, 326 # statistics.median
    .zero 100
    .long 0x25a94a70, name_112 - catalog_strings
    .word 7, 0, 0, 242, 0, 0 # isalnum
    .zero 40
    .long 0x349adc73, name_115 - catalog_strings
    .word 13, 0, 100, 0, 0, 0 # OverflowError
    .long 0x3d260273, name_116 - catalog_strings
    .word 6, 0, 0, 214, 0, 0 # rsplit
    .long 0x95cd8075, name_117 - catalog_strings
    .word 4, 47, 0, 0, 0, 0 # from
    .long 0x36588075, name_118 - catalog_strings
    .word 7, 0, 88, 0, 0, 0 # IOError
    .long 0x9444ba77, name_119 - catalog_strings
    .word 14, 0, 130, 0, 0, 0 # RecursionError
    .long 0xc7e16877, name_120 - catalog_strings
    .word 6, 0, 157, 0, 0, 0 # filter
    .long 0x98f8cc76, name_121 - catalog_strings
    .word 11, 0, 163, 0, 0, 0 # classmethod
    .long 0xa6288c7a, name_122 - catalog_strings
    .word 18, 0, 120, 0, 0, 0 # NotADirectoryError
    .long 0xa5655c7b, name_123 - catalog_strings
    .word 6, 34, 0, 0, 0, 0 # assert
    .long 0xc922bc79, name_124 - catalog_strings
    .word 4, 0, 0, 216, 0, 0 # join
    .long 0x39d39e79, name_125 - catalog_strings
    .word 10, 0, 0, 234, 0, 0 # rpartition
    .long 0x38d2967e, name_126 - catalog_strings
    .word 17, 0, 117, 0, 0, 0 # FileNotFoundError
    .long 0xf317607f, name_127 - catalog_strings
    .word 10, 0, 191, 0, 0, 0 # issubclass
    .long 0x280f9474, name_128 - catalog_strings
    .word 6, 0, 0, 257, 0, 0 # update
    .long 0x0cfb5881, name_129 - catalog_strings
    .word 4, 0, 143, 0, 0, 0 # list
    .long 0x3b391274, name_130 - catalog_strings
    .word 3, 0, 0, 259, 0, 0 # add
    .zero 100
    .long 0x16378a88, name_136 - catalog_strings
    .word 5, 0, 232, 0, 0, 0 # print
    .long 0xc6c62e89, name_137 - catalog_strings
    .word 14, 0, 72, 0, 0, 0 # ExceptionGroup
    .long 0x29b19c8a, name_138 - catalog_strings
    .word 3, 55, 0, 0, 0, 0 # not
    .zero 20
    .long 0xc5597e8c, name_140 - catalog_strings
    .word 3, 40, 0, 0, 0, 0 # def
    .long 0x5e25208d, name_141 - catalog_strings
    .word 2, 33, 0, 0, 0, 0 # as
    .zero 20
    .long 0x37c4fc8f, name_143 - catalog_strings
    .word 7, 0, 98, 0, 0, 0 # Warning
    .long 0x154a9c90, name_144 - catalog_strings
    .word 10, 0, 0, 0, 0, 301 # io.BytesIO
    .zero 80
    .long 0x7ab26495, name_149 - catalog_strings
    .word 15, 0, 0, 0, 0, 325 # statistics.mean
    .zero 80
    .long 0xdc82fc9a, name_154 - catalog_strings
    .word 13, 0, 73, 0, 0, 0 # GeneratorExit
    .long 0xbe85789a, name_155 - catalog_strings
    .word 9, 0, 0, 0, 0, 309 # math.ceil
    .long 0xdb69209c, name_156 - catalog_strings
    .word 18, 0, 139, 0, 0, 0 # UnicodeEncodeError
    .long 0xb2f3fe9d, name_157 - catalog_strings
    .word 5, 0, 0, 272, 0, 0 # flush
    .long 0x41387a9e, name_158 - catalog_strings
    .word 2, 51, 0, 0, 0, 0 # in
    .long 0xd56e609f, name_159 - catalog_strings
    .word 7, 0, 0, 258, 0, 0 # popitem
    .long 0xa11c789d, name_160 - catalog_strings
    .word 12, 0, 0, 0, 0, 311 # math.isclose
    .long 0x791be6a1, name_161 - catalog_strings
    .word 6, 0, 193, 0, 0, 0 # locals
    .long 0x3eec86a2, name_162 - catalog_strings
    .word 11, 0, 81, 0, 0, 0 # ImportError
    .long 0xd3eadaa2, name_163 - catalog_strings
    .word 17, 0, 101, 0, 0, 0 # ZeroDivisionError
    .long 0x35b41ea1, name_164 - catalog_strings
    .word 15, 0, 0, 0, 0, 302 # itertools.chain
    .long 0x349caaa5, name_165 - catalog_strings
    .word 15, 0, 76, 0, 0, 0 # ArithmeticError
    .long 0x0f29c2a6, name_166 - catalog_strings
    .word 3, 32, 0, 0, 0, 0 # and
    .long 0x6be36ea6, name_167 - catalog_strings
    .word 12, 0, 132, 0, 0, 0 # UnicodeError
    .long 0xdd4e3aa8, name_168 - catalog_strings
    .word 3, 0, 205, 0, 0, 0 # sum
    .long 0xb1b2fca6, name_169 - catalog_strings
    .word 8, 0, 0, 0, 0, 328 # sys.argv
    .zero 80
    .long 0x1dff06ae, name_174 - catalog_strings
    .word 6, 48, 0, 0, 0, 0 # global
    .long 0x6c96f2ae, name_175 - catalog_strings
    .word 5, 63, 0, 0, 0, 0 # yield
    .long 0xf7a16cae, name_176 - catalog_strings
    .word 18, 0, 92, 0, 0, 0 # StopAsyncIteration
    .long 0x9b2538b1, name_177 - catalog_strings
    .word 4, 65, 0, 0, 0, 0 # case
    .long 0x11f85eb0, name_178 - catalog_strings
    .word 5, 0, 171, 0, 0, 0 # ascii
    .long 0xd29a9cb3, name_179 - catalog_strings
    .word 8, 0, 201, 0, 0, 0 # reversed
    .zero 20
    .long 0x5669e6b5, name_181 - catalog_strings
    .word 16, 0, 118, 0, 0, 0 # InterruptedError
    .long 0x3082c8b5, name_182 - catalog_strings
    .word 17, 0, 131, 0, 0, 0 # UnboundLocalError
    .long 0x8a2c68b7, name_183 - catalog_strings
    .word 7, 0, 153, 0, 0, 0 # complex
    .zero 40
    .long 0xb8c60cba, name_186 - catalog_strings
    .word 6, 0, 159, 0, 0, 0 # object
    .long 0xb51d04ba, name_187 - catalog_strings
    .word 5, 0, 0, 219, 0, 0 # lower
    .zero 40
    .long 0xdd966abe, name_190 - catalog_strings
    .word 11, 0, 112, 0, 0, 0 # UserWarning
    .long 0x2b304abf, name_191 - catalog_strings
    .word 14, 0, 77, 0, 0, 0 # AssertionError
    .long 0x5acad8be, name_192 - catalog_strings
    .word 3, 0, 172, 0, 0, 0 # bin
    .zero 40
    .long 0xc0a5c8c3, name_195 - catalog_strings
    .word 4, 42, 0, 0, 0, 0 # elif
    .long 0xa13884c3, name_196 - catalog_strings
    .word 7, 0, 0, 217, 0, 0 # replace
    .zero 60
    .long 0xd6b302c8, name_200 - catalog_strings
    .word 8, 0, 162, 0, 0, 0 # property
    .long 0xd35ec4c9, name_201 - catalog_strings
    .word 4, 0, 229, 0, 0, 0 # open
    .zero 40
    .long 0xb0501ecc, name_204 - catalog_strings
    .word 12, 0, 89, 0, 0, 0 # WindowsError
    .long 0xf94a08cd, name_205 - catalog_strings
    .word 4, 0, 0, 227, 0, 0 # keys
    .long 0x0dc628ce, name_206 - catalog_strings
    .word 5, 61, 0, 0, 0, 0 # while
    .long 0x6acc1ccf, name_207 - catalog_strings
    .word 4, 66, 0, 0, 0, 0 # lazy
    .long 0x86aa64ce, name_208 - catalog_strings
    .word 12, 0, 123, 0, 0, 0 # TimeoutError
    .long 0x75b192d0, name_209 - catalog_strings
    .word 7, 0, 183, 0, 0, 0 # getattr
    .long 0xfadc0cd2, name_210 - catalog_strings
    .word 5, 0, 154, 0, 0, 0 # range
    .long 0xfd1b18d1, name_211 - catalog_strings
    .word 5, 0, 0, 210, 0, 0 # strip
    .long 0x112a90d4, name_212 - catalog_strings
    .word 6, 50, 0, 0, 0, 0 # import
    .long 0x692052d4, name_213 - catalog_strings
    .word 17, 0, 114, 0, 0, 0 # ChildProcessError
    .long 0x60fd26d6, name_214 - catalog_strings
    .word 16, 0, 124, 0, 0, 0 # IndentationError
    .long 0x58336ad5, name_215 - catalog_strings
    .word 3, 0, 199, 0, 0, 0 # pow
    .long 0x73cba0d8, name_216 - catalog_strings
    .word 11, 0, 84, 0, 0, 0 # MemoryError
    .long 0x2aa18ed9, name_217 - catalog_strings
    .word 8, 0, 174, 0, 0, 0 # callable
    .long 0x042bc8d1, name_218 - catalog_strings
    .word 4, 0, 0, 254, 0, 0 # sort
    .long 0x1dcf80cf, name_219 - catalog_strings
    .word 9, 0, 0, 0, 0, 305 # json.load
    .long 0xcf87c2d3, name_220 - catalog_strings
    .word 10, 0, 0, 0, 0, 321 # re.compile
    .long 0x97b9fcd7, name_221 - catalog_strings
    .word 9, 0, 0, 0, 0, 332 # time.time
    .long 0x18f8aede, name_222 - catalog_strings
    .word 13, 0, 110, 0, 0, 0 # SyntaxWarning
    .zero 20
    .long 0x37386ae0, name_224 - catalog_strings
    .word 2, 0, 189, 0, 0, 0 # id
    .long 0x1df048e0, name_225 - catalog_strings
    .word 10, 0, 207, 0, 0, 0 # __import__
    .long 0x069982e1, name_226 - catalog_strings
    .word 6, 0, 0, 223, 0, 0 # append
    .long 0xc19204e1, name_227 - catalog_strings
    .word 12, 0, 0, 235, 0, 0 # removeprefix
    .long 0x37c698e1, name_228 - catalog_strings
    .word 17, 0, 0, 0, 0, 299 # functools.partial
    .long 0xc73b68e4, name_229 - catalog_strings
    .word 9, 0, 0, 0, 0, 316 # os.getenv
    .zero 80
    .long 0xbe02ccea, name_234 - catalog_strings
    .word 5, 0, 0, 246, 0, 0 # rfind
    .zero 60
    .long 0x8e93d8ee, name_238 - catalog_strings
    .word 10, 0, 173, 0, 0, 0 # breakpoint
    .zero 100
    .long 0x843d54f4, name_244 - catalog_strings
    .word 10, 0, 0, 256, 0, 0 # setdefault
    .long 0xdbded6f4, name_245 - catalog_strings
    .word 5, 0, 0, 261, 0, 0 # union
    .zero 120
    .long 0x3e18a6fc, name_252 - catalog_strings
    .word 14, 0, 90, 0, 0, 0 # ReferenceError
    .long 0x14fa92fc, name_253 - catalog_strings
    .word 6, 0, 179, 0, 0, 0 # divmod
    .long 0xfba460fc, name_254 - catalog_strings
    .word 10, 0, 0, 208, 0, 0 # startswith
    .zero 20
    .long 0xba8b7700, name_256 - catalog_strings
    .word 21, 0, 140, 0, 0, 0 # UnicodeTranslateError
    .zero 40
    .long 0xc6270703, name_259 - catalog_strings
    .word 3, 0, 145, 0, 0, 0 # set
    .zero 20
    .long 0x3efba905, name_261 - catalog_strings
    .word 9, 0, 155, 0, 0, 0 # enumerate
    .zero 20
    .long 0x95efd307, name_263 - catalog_strings
    .word 17, 0, 74, 0, 0, 0 # KeyboardInterrupt
    .zero 20
    .long 0x9865b509, name_265 - catalog_strings
    .word 5, 0, 0, 239, 0, 0 # title
    .long 0x0631030a, name_266 - catalog_strings
    .word 12, 0, 0, 0, 0, 317 # pathlib.Path
    .long 0x9ec20b0a, name_267 - catalog_strings
    .word 16, 0, 0, 0, 0, 327 # statistics.stdev
    .long 0x366adb0c, name_268 - catalog_strings
    .word 3, 0, 230, 0, 0, 0 # len
    .zero 60
    .long 0x5b74cf10, name_272 - catalog_strings
    .word 10, 0, 0, 0, 0, 314 # os.environ
    .zero 60
    .long 0x4069e914, name_276 - catalog_strings
    .word 11, 0, 94, 0, 0, 0 # SyntaxError
    .long 0x4e388f15, name_277 - catalog_strings
    .word 2, 52, 0, 0, 0, 0 # is
    .long 0xc3589f16, name_278 - catalog_strings
    .word 3, 0, 0, 0, 286, 0 # sys
    .long 0x5e342b17, name_279 - catalog_strings
    .word 2, 0, 0, 0, 281, 0 # os
    .long 0x7b7a7318, name_280 - catalog_strings
    .word 4, 57, 0, 0, 0, 0 # pass
    .long 0xd7a2e319, name_281 - catalog_strings
    .word 3, 0, 194, 0, 0, 0 # max
    .zero 40
    .long 0x5c5da31c, name_284 - catalog_strings
    .word 16, 0, 87, 0, 0, 0 # EnvironmentError
    .zero 40
    .long 0x5f74571f, name_287 - catalog_strings
    .word 14, 0, 78, 0, 0, 0 # AttributeError
    .zero 40
    .long 0xdab5e122, name_290 - catalog_strings
    .word 10, 0, 190, 0, 0, 0 # isinstance
    .long 0x5ef9ed23, name_291 - catalog_strings
    .word 5, 58, 0, 0, 0, 0 # raise
    .long 0x0d1dd124, name_292 - catalog_strings
    .word 12, 0, 0, 236, 0, 0 # removesuffix
    .long 0x27cb3b23, name_293 - catalog_strings
    .word 5, 0, 0, 269, 0, 0 # close
    .long 0xf75e7926, name_294 - catalog_strings
    .word 7, 0, 0, 222, 0, 0 # isdigit
    .zero 20
    .long 0xb902e128, name_296 - catalog_strings
    .word 6, 0, 204, 0, 0, 0 # sorted
    .zero 20
    .long 0x0a99f72a, name_298 - catalog_strings
    .word 22, 0, 134, 0, 0, 0 # ConnectionAbortedError
    .zero 60
    .long 0xa8a3f72e, name_302 - catalog_strings
    .word 13, 0, 0, 0, 0, 320 # random.sample
    .long 0x59104d2f, name_303 - catalog_strings
    .word 13, 0, 0, 0, 0, 318 # random.choice
    .zero 20
    .long 0x92722331, name_305 - catalog_strings
    .word 5, 0, 141, 0, 0, 0 # tuple
    .long 0x9966a132, name_306 - catalog_strings
    .word 15, 0, 0, 0, 0, 297 # functools.cache
    .long 0x4a2c4b33, name_307 - catalog_strings
    .word 10, 0, 125, 0, 0, 0 # IndexError
    .long 0x48b07531, name_308 - catalog_strings
    .word 9, 0, 0, 0, 0, 315 # os.getcwd
    .zero 80
    .long 0x4c37a939, name_313 - catalog_strings
    .word 4, 0, 144, 0, 0, 0 # dict
    .long 0xdf7a6d3a, name_314 - catalog_strings
    .word 8, 0, 126, 0, 0, 0 # KeyError
    .zero 20
    .long 0x283a433c, name_316 - catalog_strings
    .word 15, 0, 104, 0, 0, 0 # EncodingWarning
    .long 0xc894953d, name_317 - catalog_strings
    .word 4, 0, 150, 0, 0, 0 # bool
    .zero 60
    .long 0x8cda6141, name_321 - catalog_strings
    .word 10, 0, 0, 0, 0, 331 # time.sleep
    .zero 40
    .long 0x38d58144, name_324 - catalog_strings
    .word 15, 0, 121, 0, 0, 0 # PermissionError
    .zero 20
    .long 0x8037f946, name_326 - catalog_strings
    .word 6, 0, 0, 0, 288, 0 # typing
    .zero 40
    .long 0xaa7d7949, name_329 - catalog_strings
    .word 6, 0, 0, 224, 0, 0 # extend
    .long 0xd897c94a, name_330 - catalog_strings
    .word 18, 0, 122, 0, 0, 0 # ProcessLookupError
    .long 0xfeb49d4a, name_331 - catalog_strings
    .word 3, 0, 188, 0, 0, 0 # hex
    .long 0x2de42d4c, name_332 - catalog_strings
    .word 14, 0, 111, 0, 0, 0 # UnicodeWarning
    .long 0x5127f14d, name_333 - catalog_strings
    .word 4, 68, 142, 0, 0, 0 # type
    .zero 20
    .long 0xc5bc8f4f, name_335 - catalog_strings
    .word 18, 0, 103, 0, 0, 0 # DeprecationWarning
    .long 0xb345874f, name_336 - catalog_strings
    .word 6, 0, 0, 241, 0, 0 # decode
    .long 0x58547550, name_337 - catalog_strings
    .word 2, 0, 0, 0, 284, 0 # re
    .long 0xb99d8552, name_338 - catalog_strings
    .word 6, 0, 182, 0, 0, 0 # format
    .zero 60
    .long 0xd6b4cf56, name_342 - catalog_strings
    .word 4, 0, 200, 0, 0, 0 # repr
    .long 0xc98f4557, name_343 - catalog_strings
    .word 3, 0, 195, 0, 0, 0 # min
    .long 0x1bec8758, name_344 - catalog_strings
    .word 12, 0, 102, 0, 0, 0 # BytesWarning
    .long 0x540ca757, name_345 - catalog_strings
    .word 3, 0, 0, 225, 0, 0 # get
    .long 0xa768515a, name_346 - catalog_strings
    .word 8, 0, 137, 0, 0, 0 # TabError
    .long 0xbdf0855a, name_347 - catalog_strings
    .word 4, 0, 0, 218, 0, 0 # find
    .long 0x1f3c115c, name_348 - catalog_strings
    .word 7, 0, 185, 0, 0, 0 # hasattr
    .long 0x0c901f5d, name_349 - catalog_strings
    .word 15, 0, 115, 0, 0, 0 # ConnectionError
    .long 0x1ff4c95e, name_350 - catalog_strings
    .word 25, 0, 107, 0, 0, 0 # PendingDeprecationWarning
    .long 0xbe269f5c, name_351 - catalog_strings
    .word 5, 0, 0, 267, 0, 0 # write
    .zero 100
    .long 0x8b2a3365, name_357 - catalog_strings
    .word 5, 0, 170, 0, 0, 0 # anext
    .long 0x225c7b66, name_358 - catalog_strings
    .word 8, 0, 0, 238, 0, 0 # casefold
    .long 0x75469f67, name_359 - catalog_strings
    .word 22, 0, 135, 0, 0, 0 # ConnectionRefusedError
    .long 0x1888a566, name_360 - catalog_strings
    .word 9, 0, 0, 0, 276, 0 # functools
    .zero 20
    .long 0x697f876a, name_362 - catalog_strings
    .word 13, 0, 105, 0, 0, 0 # FutureWarning
    .long 0x78f2fb6a, name_363 - catalog_strings
    .word 15, 0, 133, 0, 0, 0 # BrokenPipeError
    .long 0xf979c16c, name_364 - catalog_strings
    .word 13, 0, 93, 0, 0, 0 # StopIteration
    .long 0xc1cee36d, name_365 - catalog_strings
    .word 14, 0, 109, 0, 0, 0 # RuntimeWarning
    .long 0xda0c196e, name_366 - catalog_strings
    .word 1, 64, 0, 0, 0, 0 # _
    .long 0x7a6c196c, name_367 - catalog_strings
    .word 14, 0, 0, 0, 0, 292 # csv.DictReader
    .long 0xe0012b70, name_368 - catalog_strings
    .word 7, 0, 0, 0, 0, 312 # math.pi
    .zero 20
    .long 0x761b7172, name_370 - catalog_strings
    .word 8, 0, 0, 221, 0, 0 # swapcase
    .zero 20
    .long 0x0a85ab74, name_372 - catalog_strings
    .word 3, 0, 175, 0, 0, 0 # chr
    .long 0xecea7774, name_373 - catalog_strings
    .word 17, 0, 0, 0, 0, 290 # collections.deque
    .zero 40
    .long 0xc9648178, name_376 - catalog_strings
    .word 5, 37, 0, 0, 0, 0 # break
    .long 0xbfd1cf78, name_377 - catalog_strings
    .word 8, 0, 0, 0, 0, 329 # sys.exit
    .zero 20
    .long 0xf9d86f7b, name_379 - catalog_strings
    .word 5, 0, 231, 0, 0, 0 # input
    .long 0x3457d57c, name_380 - catalog_strings
    .word 7, 0, 203, 0, 0, 0 # setattr
    .long 0x64f4097b, name_381 - catalog_strings
    .word 7, 0, 0, 243, 0, 0 # isalpha
    .zero 60
    .long 0xf0864181, name_385 - catalog_strings
    .word 7, 0, 0, 260, 0, 0 # discard
    .zero 20
    .long 0xadd24383, name_387 - catalog_strings
    .word 11, 0, 79, 0, 0, 0 # BufferError
    .long 0x5d342984, name_388 - catalog_strings
    .word 2, 56, 0, 0, 0, 0 # or
    .long 0xa6c45d85, name_389 - catalog_strings
    .word 5, 0, 152, 0, 0, 0 # float
    .zero 80
    .long 0x3a68cd8a, name_394 - catalog_strings
    .word 5, 0, 169, 0, 0, 0 # aiter
    .long 0xb892318a, name_395 - catalog_strings
    .word 17, 0, 0, 0, 0, 330 # time.perf_counter
    .long 0xdba8e38c, name_396 - catalog_strings
    .word 10, 0, 0, 0, 0, 291 # csv.reader
    .long 0xdc0bbf8d, name_397 - catalog_strings
    .word 5, 36, 0, 0, 0, 0 # await
    .zero 20
    .long 0x3ab7cf8f, name_399 - catalog_strings
    .word 10, 0, 160, 0, 0, 0 # memoryview
    .long 0xacf38390, name_400 - catalog_strings
    .word 3, 46, 0, 0, 0, 0 # for
    .long 0xc24bd190, name_401 - catalog_strings
    .word 3, 0, 147, 0, 0, 0 # str
    .long 0x3a79338f, name_402 - catalog_strings
    .word 5, 0, 0, 226, 0, 0 # items
    .long 0xccea6d90, name_403 - catalog_strings
    .word 8, 0, 0, 0, 275, 0 # datetime
    .long 0xe962b194, name_404 - catalog_strings
    .word 3, 0, 178, 0, 0, 0 # dir
    .long 0xee88998f, name_405 - catalog_strings
    .word 4, 0, 0, 0, 280, 0 # math
    .long 0x7e202f96, name_406 - catalog_strings
    .word 5, 67, 0, 0, 0, 0 # match
    .long 0x59d93395, name_407 - catalog_strings
    .word 9, 0, 0, 0, 0, 313 # math.sqrt
    .zero 120
    .long 0x3b9ed59e, name_414 - catalog_strings
    .word 7, 0, 176, 0, 0, 0 # compile
    .zero 20
    .long 0x991deba0, name_416 - catalog_strings
    .word 3, 0, 198, 0, 0, 0 # ord
    .zero 20
    .long 0xc617f7a2, name_418 - catalog_strings
    .word 4, 0, 0, 271, 0, 0 # tell
    .long 0x2f1d89a3, name_419 - catalog_strings
    .word 8, 0, 0, 209, 0, 0 # endswith
    .zero 40
    .long 0x423ac1a6, name_422 - catalog_strings
    .word 10, 0, 0, 0, 0, 308 # json.dumps
    .zero 20
    .long 0x9c0c3ba8, name_424 - catalog_strings
    .word 7, 45, 0, 0, 0, 0 # finally
    .long 0x1f2245a8, name_425 - catalog_strings
    .word 6, 0, 0, 0, 0, 324 # re.sub
    .zero 20
    .long 0x090aa9ab, name_427 - catalog_strings
    .word 5, 0, 0, 248, 0, 0 # index
    .long 0x6ba049ac, name_428 - catalog_strings
    .word 19, 0, 0, 0, 0, 289 # collections.Counter
    .long 0x9fe721ac, name_429 - catalog_strings
    .word 14, 0, 0, 0, 0, 319 # random.randint
    .zero 60
    .long 0xdfa2efb1, name_433 - catalog_strings
    .word 3, 0, 158, 0, 0, 0 # map
    .long 0x5745c7b1, name_434 - catalog_strings
    .word 4, 0, 0, 270, 0, 0 # seek
    .long 0x8e02d7b3, name_435 - catalog_strings
    .word 12, 0, 91, 0, 0, 0 # RuntimeError
    .long 0x4dd597b4, name_436 - catalog_strings
    .word 18, 0, 138, 0, 0, 0 # UnicodeDecodeError
    .long 0xab8273b4, name_437 - catalog_strings
    .word 3, 0, 156, 0, 0, 0 # zip
    .long 0xae5c87b5, name_438 - catalog_strings
    .word 7, 0, 0, 245, 0, 0 # isspace
    .long 0xf97663b7, name_439 - catalog_strings
    .word 17, 0, 119, 0, 0, 0 # IsADirectoryError
    .long 0x46abe7b7, name_440 - catalog_strings
    .word 4, 0, 206, 0, 0, 0 # vars
    .long 0x7314b1b9, name_441 - catalog_strings
    .word 7, 0, 177, 0, 0, 0 # delattr
    .zero 40
    .long 0x6e1bf1bc, name_444 - catalog_strings
    .word 9, 0, 0, 244, 0, 0 # isdecimal
    .zero 40
    .long 0x85ee37bf, name_447 - catalog_strings
    .word 6, 59, 0, 0, 0, 0 # return
    .zero 80
    .long 0x13254bc4, name_452 - catalog_strings
    .word 3, 0, 167, 0, 0, 0 # all
    .long 0xcedfa3c5, name_453 - catalog_strings
    .word 4, 0, 0, 264, 0, 0 # read
    .long 0xe0282fc6, name_454 - catalog_strings
    .word 11, 0, 0, 0, 273, 0 # collections
    .long 0xda0801c7, name_455 - catalog_strings
    .word 8, 54, 0, 0, 0, 0 # nonlocal
    .long 0x6be1e5c8, name_456 - catalog_strings
    .word 12, 0, 0, 262, 0, 0 # intersection
    .zero 40
    .long 0x0e05f7cb, name_459 - catalog_strings
    .word 18, 0, 99, 0, 0, 0 # FloatingPointError
    .long 0xdee365cc, name_460 - catalog_strings
    .word 10, 0, 75, 0, 0, 0 # SystemExit
    .long 0x30a3d1cc, name_461 - catalog_strings
    .word 16, 0, 82, 0, 0, 0 # ImportCycleError
    .long 0xbc4287cb, name_462 - catalog_strings
    .word 16, 0, 0, 0, 0, 304 # itertools.islice
    .zero 20
    .long 0x51335fd0, name_464 - catalog_strings
    .word 3, 0, 0, 251, 0, 0 # pop
    .long 0xcec577d1, name_465 - catalog_strings
    .word 4, 0, 186, 0, 0, 0 # hash
    .long 0x4f6741d2, name_466 - catalog_strings
    .word 9, 0, 0, 0, 0, 323 # re.search
    .long 0xd9bed9d3, name_467 - catalog_strings
    .word 11, 0, 83, 0, 0, 0 # LookupError
    .long 0xf77e01d4, name_468 - catalog_strings
    .word 5, 0, 165, 0, 0, 0 # super
    .zero 40
    .long 0xa9fd35d7, name_471 - catalog_strings
    .word 10, 0, 0, 268, 0, 0 # writelines
    .zero 20
    .long 0xc1d217d9, name_473 - catalog_strings
    .word 13, 0, 69, 0, 0, 0 # BaseException
    .zero 180
    .long 0x87b82de3, name_483 - catalog_strings
    .word 5, 0, 0, 213, 0, 0 # split
    .long 0xf0022be3, name_484 - catalog_strings
    .word 10, 0, 0, 237, 0, 0 # capitalize
    .long 0x5d3c9be4, name_485 - catalog_strings
    .word 4, 0, 0, 0, 287, 0 # time
    .zero 20
    .long 0x1577cde7, name_487 - catalog_strings
    .word 7, 0, 184, 0, 0, 0 # globals
    .long 0xc63843e8, name_488 - catalog_strings
    .word 19, 0, 127, 0, 0, 0 # ModuleNotFoundError
    .long 0x5cb68de8, name_489 - catalog_strings
    .word 4, 0, 196, 0, 0, 0 # next
    .long 0x7f0571ea, name_490 - catalog_strings
    .word 6, 53, 0, 0, 0, 0 # lambda
    .zero 20
    .long 0xe6aeb1ec, name_492 - catalog_strings
    .word 10, 0, 97, 0, 0, 0 # ValueError
    .zero 20
    .long 0xa6ca33ee, name_494 - catalog_strings
    .word 10, 0, 0, 215, 0, 0 # splitlines
    .zero 20
    .long 0xbdbf5bf0, name_496 - catalog_strings
    .word 4, 43, 0, 0, 0, 0 # else
    .long 0x38adcbf0, name_497 - catalog_strings
    .word 6, 44, 0, 0, 0, 0 # except
    .long 0x1d0f4df0, name_498 - catalog_strings
    .word 18, 0, 70, 0, 0, 0 # BaseExceptionGroup
    .long 0x142b57f1, name_499 - catalog_strings
    .word 9, 0, 0, 0, 0, 307 # json.dump
    .long 0x39b1ddf4, name_500 - catalog_strings
    .word 5, 0, 0, 247, 0, 0 # count
    .long 0xa9a7a7f4, name_501 - catalog_strings
    .word 10, 0, 0, 0, 0, 306 # json.loads
    .zero 40
    .long 0x977555f8, name_504 - catalog_strings
    .word 5, 29, 0, 0, 0, 0 # False
    .zero 20
    .long 0x3871a3fa, name_506 - catalog_strings
    .word 4, 0, 187, 0, 0, 0 # help
    .long 0x304ff7fb, name_507 - catalog_strings
    .word 4, 30, 0, 0, 0, 0 # None
    .zero 20
    .long 0xdb9215fd, name_509 - catalog_strings
    .word 6, 0, 0, 250, 0, 0 # remove
    .zero 20
    .long 0xab3e0bff, name_511 - catalog_strings
    .word 5, 38, 0, 0, 0, 0 # class
