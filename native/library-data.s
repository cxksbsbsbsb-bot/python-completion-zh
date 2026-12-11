# Both lookup levels are sorted by byte order. Use the canonical import path,
# not a project's alias. Each name is case-sensitive and all bodies are UTF-8.
#
# Member kinds are retained for auditing. 1=function, 2=class, 3=constant,
# 4=attribute, 5=module, 6=method, 7=known callable represented as a
# value in some stubs. The untyped lookup ABI returns the body only.
.macro item phase, scope, key, kind, body
    .if \phase == 0
.Lname_\scope\()_\key: .ascii "\key"
.Lname_end_\scope\()_\key:
.Ldoc_\scope\()_\key: .asciz "\body"
    .else
    .long .Lname_\scope\()_\key - library_text_base
    .long .Ldoc_\scope\()_\key - library_text_base
    .short .Lname_end_\scope\()_\key - .Lname_\scope\()_\key
    .byte \kind, 0
    .endif
.endm

.macro scope phase, group, key, body
    .if \phase == 0
.Lscope_name_\group: .ascii "\key"
.Lscope_name_end_\group:
.Lscope_doc_\group: .asciz "\body"
    members_\group 0
    .elseif \phase == 1
    .balign 4
.Lscope_members_\group:
    members_\group 1
.Lscope_members_end_\group:
    .else
    .long .Lscope_name_\group - library_text_base
    .long .Lscope_doc_\group - library_text_base
    .long .Lscope_members_\group - library_text_base
    .short (.Lscope_members_end_\group - .Lscope_members_\group) / 12
    .short .Lscope_name_end_\group - .Lscope_name_\group
    .endif
.endm

# Re-exports of public objects use the same member table and descriptions.
.macro alias_scope phase, alias_id, group, key
    .if \phase == 0
.Lalias_name_\alias_id: .ascii "\key"
.Lalias_name_end_\alias_id:
    .elseif \phase == 2
    .long .Lalias_name_\alias_id - library_text_base
    .long .Lscope_doc_\group - library_text_base
    .long .Lscope_members_\group - library_text_base
    .short (.Lscope_members_end_\group - .Lscope_members_\group) / 12
    .short .Lalias_name_end_\alias_id - .Lalias_name_\alias_id
    .endif
.endm

.macro members_collections phase
    item \phase, collections, ChainMap, 2, "把多个映射组织成一个查询视图, 查找按传入顺序进行, 写入默认落在第一个映射."
    item \phase, collections, Counter, 2, "按元素统计出现次数, 例如统计各模型出现了多少次."
    item \phase, collections, OrderedDict, 2, "保留插入顺序的映射, 提供主动移动元素位置等操作."
    item \phase, collections, defaultdict, 2, "按键访问缺失项时, 调用指定工厂生成并保存默认值. 例如用 list 创建每组的空列表."
    item \phase, collections, deque, 2, "双端队列, 适合在左右两端快速添加和移除元素."
    item \phase, collections, namedtuple, 1, "创建可按名字读取字段的元组类型."
.endm

.macro members_counter phase
    item \phase, counter, elements, 6, "按统计次数重复产生元素. 次数小于 1 的元素会跳过."
    item \phase, counter, most_common, 6, "按出现次数从多到少返回 (元素, 次数) 列表. 可以限制只取前几项."
    item \phase, counter, subtract, 6, "减去另一组元素或映射记录的次数, 可以得到 0 或负数."
    item \phase, counter, total, 6, "把计数器中的所有次数加起来."
    item \phase, counter, update, 6, "把新一批元素或映射的次数累加到现有计数."
.endm

.macro members_deque phase
    item \phase, deque, append, 6, "把一个元素加到队列右侧."
    item \phase, deque, appendleft, 6, "把一个元素加到队列左侧."
    item \phase, deque, clear, 6, "清除队列中的所有元素."
    item \phase, deque, extend, 6, "按迭代顺序将多个元素加到队列右侧."
    item \phase, deque, extendleft, 6, "依次把元素加到队列左侧. 放入后的相对顺序与输入相反."
    item \phase, deque, maxlen, 4, "队列的容量上限, 无上限时是 None."
    item \phase, deque, pop, 6, "删除并返回队列最右边的元素."
    item \phase, deque, popleft, 6, "删除并返回队列最左边的元素."
    item \phase, deque, rotate, 6, "把队列转动若干步. 正数向右, 负数向左."
.endm

.macro members_csv phase
    item \phase, csv, DictReader, 2, "把 CSV 每行读成字典, 通常使用首行作为列名."
    item \phase, csv, DictWriter, 2, "按给定列名和顺序把字典写成 CSV 表格行."
    item \phase, csv, Error, 2, "CSV 解析或写入发生错误时使用的异常类型."
    item \phase, csv, Sniffer, 2, "根据文本样本推测分隔符等 CSV 格式信息."
    item \phase, csv, get_dialect, 1, "按名称取得已注册的 CSV 格式配置."
    item \phase, csv, list_dialects, 1, "列出已注册的 CSV 格式名称."
    item \phase, csv, reader, 1, "逐行解析分隔文本, 每行通常返回字符串列表."
    item \phase, csv, register_dialect, 1, "登记一套可按名称复用的 CSV 读写规则."
    item \phase, csv, writer, 1, "将多项值组合成分隔文本, 写入打开的文件或其他可写对象."
.endm

.macro members_csv_reader phase
    item \phase, csv_reader, fieldnames, 4, "存放每列对应的字典键名. 未显式传入时, 通常从首行读取."
    item \phase, csv_reader, line_num, 4, "已经从输入源读过的物理行数. 一个 CSV 记录可以占多行."
.endm

.macro members_csv_writer phase
    item \phase, csv_writer, writeheader, 6, "将创建写入器时指定的列名写成一行表头."
    item \phase, csv_writer, writerow, 6, "把一个字典按指定列顺序写成一条 CSV 记录."
    item \phase, csv_writer, writerows, 6, "逐条写入多个字典对应的 CSV 记录."
.endm

.macro members_datetime phase
    item \phase, datetime, UTC, 3, "协调世界时的固定时区对象, 是 timezone.utc 的别名."
    item \phase, datetime, date, 2, "表示没有时分秒的日期, 包含年, 月和日."
    item \phase, datetime, datetime, 2, "表示日期和时刻, 可以附带时区信息."
    item \phase, datetime, time, 2, "表示一天内的时刻, 可以附带时区信息."
    item \phase, datetime, timedelta, 2, "表示一段时间, 可以用于日期加减和计算时间差."
    item \phase, datetime, timezone, 2, "表示与协调世界时相差固定时长的时区."
    item \phase, datetime, tzinfo, 2, "时区对象的抽象基类."
.endm

.macro members_date phase
    item \phase, date, day, 4, "保存这个日期在当前月份中的第几天."
    item \phase, date, fromisoformat, 6, "从支持的 ISO 日期文本解析日期, 例如 '2026-12-11'."
    item \phase, date, isoformat, 6, "把日期转换成 YYYY-MM-DD 形式的字符串."
    item \phase, date, month, 4, "保存月份, 范围为 1 到 12."
    item \phase, date, replace, 6, "生成替换了指定日期字段的新日期对象."
    item \phase, date, strftime, 6, "按给定格式生成日期字符串. 例如用 %Y 取得四位年份."
    item \phase, date, today, 6, "根据系统本地时间返回今天的日期."
    item \phase, date, weekday, 6, "返回星期中的数字, 周一为 0, 周日为 6."
    item \phase, date, year, 4, "保存年份整数, 例如 2026."
.endm

.macro members_datetime_class phase
    item \phase, datetime_class, astimezone, 6, "转换到另一个时区, 对带时区的对象保持同一实际时刻."
    item \phase, datetime_class, combine, 6, "将日期对象和时刻对象合成为一个日期时间对象."
    item \phase, datetime_class, date, 6, "从日期时间中取出日期部分."
    item \phase, datetime_class, fromisoformat, 6, "从支持的 ISO 日期时间文本解析时间, 可以读取文本里的 UTC 偏移."
    item \phase, datetime_class, fromtimestamp, 6, "把 Unix 时间戳转换成日期时间. 可传入 tz 指定时区."
    item \phase, datetime_class, isoformat, 6, "按 ISO 风格生成日期时间字符串, 带时区时包含偏移."
    item \phase, datetime_class, now, 6, "取得当前日期和时刻. 用 tz 参数指定所需时区."
    item \phase, datetime_class, replace, 6, "生成替换了指定字段的新对象, 直接替换 tzinfo 不会换算时刻."
    item \phase, datetime_class, strftime, 6, "按照指定格式把日期和时间转换成文本."
    item \phase, datetime_class, strptime, 6, "按照指定格式解析日期和时间字符串."
    item \phase, datetime_class, time, 6, "取出时分秒等时间字段, 结果不携带原来的 tzinfo."
    item \phase, datetime_class, timestamp, 6, "返回 Unix 时间戳, 单位为秒. 无时区时按系统本地时间解释."
    item \phase, datetime_class, tzinfo, 4, "保存时区对象, 无时区信息时为 None."
.endm

.macro members_timedelta phase
    item \phase, timedelta, days, 4, "保存归一化后的整天部分."
    item \phase, timedelta, microseconds, 4, "保存归一化后的零散微秒部分."
    item \phase, timedelta, seconds, 4, "保存不足一天的秒数部分. 要取整段时长, 可用 total_seconds."
    item \phase, timedelta, total_seconds, 6, "将包括天数和微秒在内的整段时长换算为秒."
.endm

.macro members_functools phase
    item \phase, functools, cache, 1, "缓存函数每组参数对应的返回值, 缓存没有条数上限."
    item \phase, functools, cached_property, 2, "首次读取实例属性时计算并保存结果, 后续读取已保存的值."
    item \phase, functools, cmp_to_key, 1, "把传统的双参数比较函数转换成排序 key 可使用的函数."
    item \phase, functools, lru_cache, 1, "缓存函数近期调用的结果. 达到上限时淘汰最久未使用的缓存项."
    item \phase, functools, partial, 2, "先固定一部分参数, 得到以后只需填写剩余参数的可调用对象."
    item \phase, functools, reduce, 1, "将前一步的结果和下一项依次交给函数, 最终得到一个值."
    item \phase, functools, singledispatch, 1, "根据第一个参数的类型分派到所登记的函数实现."
    item \phase, functools, wraps, 1, "在包装函数上保留原函数的名称, 文档等信息."
.endm

.macro members_itertools phase
    item \phase, itertools, accumulate, 2, "逐项产生累计结果. 默认相加, 也可以指定其他累计规则."
    item \phase, itertools, batched, 2, "把输入依次分成固定大小的元组. 最后一批可能较短."
    item \phase, itertools, chain, 2, "依次遍历多个可迭代对象, 让它们像同一份数据."
    item \phase, itertools, combinations, 2, "生成指定长度的选法, 每个位置只选一次, 不重复排列顺序."
    item \phase, itertools, compress, 2, "按照另一组真假值逐项筛选, 只产生对应为真的数据项."
    item \phase, itertools, count, 2, "不断产生等步长数值. 需要使用方决定在何时停止."
    item \phase, itertools, cycle, 2, "遍历输入并缓存已读值, 然后无限重复这些值."
    item \phase, itertools, dropwhile, 2, "跳过开头满足条件的值. 第一次条件为假后, 保留余下所有值."
    item \phase, itertools, filterfalse, 2, "只产生条件函数返回假的数据项."
    item \phase, itertools, groupby, 2, "把连续且键相同的输入分为一组. 要将同键数据聚在一起时可先排序."
    item \phase, itertools, islice, 2, "按位置范围依次从迭代对象取值, 不必把输入提前读成列表."
    item \phase, itertools, pairwise, 2, "依次生成相邻两项组成的元组, 如 (A, B), (B, C)."
    item \phase, itertools, permutations, 2, "从不同输入位置选项, 生成指定长度的各个排列顺序."
    item \phase, itertools, product, 2, "生成各组输入位置的笛卡尔积, 相当于逐层嵌套循环."
    item \phase, itertools, repeat, 2, "把同一个值反复产生若干次. 未指定次数时会持续重复."
    item \phase, itertools, starmap, 2, "把每项中的多个值拆成参数, 调用函数并逐个产生结果."
    item \phase, itertools, takewhile, 2, "从头逐项返回满足条件的值, 遇到第一项不满足时停止."
    item \phase, itertools, tee, 1, "从输入分出多个可独立推进的迭代器. 消费进度不同时需要缓存."
    item \phase, itertools, zip_longest, 2, "按位置合并多组数据, 较短的输入用指定值补齐."
.endm

.macro members_chain phase
    item \phase, chain, from_iterable, 6, "接收一个包含多组数据的迭代对象, 依次遍历每组中的元素."
.endm

.macro members_json phase
    item \phase, json, JSONDecodeError, 2, "JSON 文本无效时的异常, 包含出错位置等信息."
    item \phase, json, JSONDecoder, 2, "提供从 JSON 文本解析 Python 数据的解码器."
    item \phase, json, JSONEncoder, 2, "提供把 Python 数据编码成 JSON 的编码器, 可以扩充默认转换规则."
    item \phase, json, dump, 1, "把 Python 数据序列化为 JSON 并写到文件式对象."
    item \phase, json, dumps, 1, "把 Python 数据序列化为 JSON 字符串. indent 可以设置缩进."
    item \phase, json, load, 1, "读取文件式对象中的 JSON, 返回解析后的 Python 数据."
    item \phase, json, loads, 1, "解析已有的 JSON 文本或字节, 返回对应的 Python 数据."
.endm

.macro members_math phase
    item \phase, math, acos, 1, "返回反余弦值, 单位为弧度."
    item \phase, math, asin, 1, "返回反正弦值, 单位为弧度."
    item \phase, math, atan, 1, "返回反正切值, 单位为弧度."
    item \phase, math, atan2, 1, "根据 y 和 x 计算向量与正 x 轴的夹角, 保留象限信息."
    item \phase, math, ceil, 1, "向上取整, 返回不小于该数的最小整数."
    item \phase, math, comb, 1, "计算从 n 项里选 k 项的组合数."
    item \phase, math, copysign, 1, "取第一个数的大小, 使用第二个数的正负符号."
    item \phase, math, cos, 1, "计算弧度角的余弦值."
    item \phase, math, degrees, 1, "把弧度换算为角度."
    item \phase, math, dist, 1, "计算两个同维坐标之间的欧氏距离."
    item \phase, math, e, 3, "自然对数的底, 约为 2.71828."
    item \phase, math, exp, 1, "计算自然常数 e 的指定次幂."
    item \phase, math, factorial, 1, "计算非负整数的阶乘."
    item \phase, math, floor, 1, "向下取整, 返回不大于该数的最大整数."
    item \phase, math, fsum, 1, "使用额外精度跟踪加法误差, 对浮点数求和."
    item \phase, math, gcd, 1, "计算整数的最大公约数."
    item \phase, math, hypot, 1, "计算坐标分量组成的向量长度."
    item \phase, math, inf, 3, "表示浮点正无穷."
    item \phase, math, isclose, 1, "按相对容差和绝对容差判断两个数是否足够接近."
    item \phase, math, isfinite, 1, "检查数值是否为有限数, 无穷和 NaN 都会得到 False."
    item \phase, math, isinf, 1, "判断是否为正无穷或负无穷."
    item \phase, math, isnan, 1, "检查一个浮点值是否为 NaN."
    item \phase, math, isqrt, 1, "返回非负整数平方根向下取整的结果."
    item \phase, math, lcm, 1, "计算整数的最小公倍数."
    item \phase, math, log, 1, "计算对数. 不给底数时计算自然对数."
    item \phase, math, log10, 1, "计算以 10 为底的对数."
    item \phase, math, log2, 1, "计算以 2 为底的对数."
    item \phase, math, nan, 3, "表示浮点的非数值. 可用 isnan 判断."
    item \phase, math, perm, 1, "计算从 n 项中依次选择 k 项的排列数."
    item \phase, math, pi, 3, "圆周率的浮点近似值, 约为 3.14159."
    item \phase, math, pow, 1, "按浮点数计算乘方."
    item \phase, math, prod, 1, "将输入中的各项相乘."
    item \phase, math, radians, 1, "把角度换算为弧度."
    item \phase, math, sin, 1, "计算弧度角的正弦值."
    item \phase, math, sqrt, 1, "计算非负数的平方根."
    item \phase, math, tan, 1, "计算弧度角的正切值."
    item \phase, math, tau, 3, "表示两倍圆周率, 对应一整圈的弧度数."
    item \phase, math, trunc, 1, "去掉小数部分, 向 0 取整."
.endm

.macro members_os phase
    item \phase, os, PathLike, 2, "支持转换成文件系统路径的对象接口."
    item \phase, os, chdir, 1, "改变当前进程的工作目录."
    item \phase, os, environ, 4, "当前进程环境变量的映射, 可以按名称读取或修改."
    item \phase, os, fspath, 1, "从路径对象取出底层字符串或字节路径."
    item \phase, os, getcwd, 1, "返回当前进程的工作目录."
    item \phase, os, getenv, 1, "按名称读取环境变量. 缺少该变量时返回指定的默认值."
    item \phase, os, listdir, 1, "返回指定目录中各项目的名称, 不包含路径前缀."
    item \phase, os, makedirs, 1, "创建目录及尚不存在的上级目录."
    item \phase, os, mkdir, 1, "创建一层目录. 上级目录需要已存在."
    item \phase, os, name, 3, "返回操作系统接口的类别名称, 如 nt 或 posix."
    item \phase, os, path, 5, "操作路径文本及查询文件或目录信息的接口."
    item \phase, os, remove, 1, "删除一个文件. 空目录可用 rmdir 移除."
    item \phase, os, rename, 1, "重命名或移动文件和目录, 已存在目标的行为依赖平台及对象类型."
    item \phase, os, replace, 1, "重命名或移动到目标路径, 可在平台允许时替换已有目标文件."
    item \phase, os, rmdir, 1, "移除空目录."
    item \phase, os, scandir, 1, "迭代目录项, 每项同时提供名称和部分文件类型信息."
    item \phase, os, sep, 3, "当前系统的目录分隔字符."
    item \phase, os, stat, 1, "查询文件大小, 权限和修改时间等元数据."
    item \phase, os, unlink, 1, "删除文件的目录项, 用法与 remove 相同."
    item \phase, os, walk, 1, "遍历目录树, 每步给出当前目录路径, 子目录名与文件名列表."
.endm

.macro members_os_path phase
    item \phase, os_path, abspath, 1, "把路径计算为规范化的绝对路径, 相对路径以当前工作目录为起点."
    item \phase, os_path, basename, 1, "返回路径最后一部分. 路径以分隔符结尾时结果可能为空."
    item \phase, os_path, commonpath, 1, "按目录组成部分找出多个路径共有的最长路径."
    item \phase, os_path, dirname, 1, "返回路径最后一部分之前的目录路径."
    item \phase, os_path, exists, 1, "检查路径是否存在. 已失效的符号链接也会得到 False."
    item \phase, os_path, expanduser, 1, "尝试把路径开头的波浪号替换为用户主目录."
    item \phase, os_path, expandvars, 1, "按当前环境变量展开路径字符串中的变量引用."
    item \phase, os_path, getmtime, 1, "返回文件或目录的最后修改时间, 单位为自 Unix 纪元起的秒数."
    item \phase, os_path, getsize, 1, "查询路径所指项目的大小, 单位为字节."
    item \phase, os_path, isabs, 1, "按当前系统的路径规则判断路径是否为绝对路径."
    item \phase, os_path, isdir, 1, "检查路径是否指向已存在的目录."
    item \phase, os_path, isfile, 1, "检查路径是否指向已存在的普通文件."
    item \phase, os_path, islink, 1, "检查路径是否是符号链接."
    item \phase, os_path, join, 1, "按系统规则拼接路径部分. 后面的绝对路径可取代已有的部分."
    item \phase, os_path, normpath, 1, "整理路径分隔符及点号成分, 不查询文件系统."
    item \phase, os_path, realpath, 1, "返回规范路径, 并尽可能解析符号链接."
    item \phase, os_path, relpath, 1, "计算从给定起点走到目标位置所需的相对路径, 不访问文件系统."
    item \phase, os_path, split, 1, "把路径分成前面的路径和最后一个名称."
    item \phase, os_path, splitext, 1, "把路径分成不带最后扩展名的部分和扩展名."
.endm

.macro members_pathlib phase
    item \phase, pathlib, Path, 2, "创建可查询文件系统并读写文件的路径对象."
    item \phase, pathlib, PosixPath, 2, "表示实际 POSIX 文件路径. 可用 Path 取得当前系统适配的类."
    item \phase, pathlib, PurePath, 2, "按路径规则处理名称和拼接, 不访问文件系统."
    item \phase, pathlib, PurePosixPath, 2, "按 POSIX 规则操作路径文本."
    item \phase, pathlib, PureWindowsPath, 2, "按 Windows 规则操作路径文本."
    item \phase, pathlib, WindowsPath, 2, "表示实际 Windows 文件路径. 可用 Path 取得当前系统适配的类."
.endm

.macro members_path phase
    item \phase, path, absolute, 6, "把路径变成绝对路径, 不解析符号链接."
    item \phase, path, as_posix, 6, "返回使用正斜杠作为目录分隔符的路径字符串."
    item \phase, path, cwd, 6, "返回当前工作目录对应的路径对象."
    item \phase, path, exists, 6, "检查文件系统中是否存在这个路径."
    item \phase, path, expanduser, 6, "把路径开头的波浪号展开为用户主目录."
    item \phase, path, glob, 6, "在当前目录下按路径模式查找项目. 例如 '*.txt' 查找文本文件."
    item \phase, path, home, 6, "返回当前用户主目录对应的路径对象."
    item \phase, path, is_absolute, 6, "按这个路径对象的格式判断路径是否为绝对路径."
    item \phase, path, is_dir, 6, "检查这个路径是否指向目录."
    item \phase, path, is_file, 6, "检查这个路径是否指向普通文件."
    item \phase, path, is_relative_to, 6, "检查路径文本是否处于给定路径之下, 不查询文件系统."
    item \phase, path, is_symlink, 6, "检查这个路径本身是否为符号链接."
    item \phase, path, iterdir, 6, "逐个给出目录里的项目, 每项都是路径对象."
    item \phase, path, joinpath, 6, "拼接路径部分, 返回新的路径对象."
    item \phase, path, match, 6, "检查路径是否匹配给定的通配模式."
    item \phase, path, mkdir, 6, "创建目录. parents=True 时一并创建缺失的父目录."
    item \phase, path, name, 4, "表示路径最后一部分, 通常是文件名或目录名."
    item \phase, path, open, 6, "打开路径指向的文件. mode 决定读写方式, encoding 指定文本编码."
    item \phase, path, parent, 4, "表示从路径文本中得到的上一级目录."
    item \phase, path, parents, 4, "按由近到远的顺序提供路径的各级上级目录."
    item \phase, path, parts, 4, "以元组保存路径的各个组成部分."
    item \phase, path, read_bytes, 6, "一次性读取文件的全部二进制数据并关闭文件."
    item \phase, path, read_text, 6, "把整个文件读成字符串并关闭文件. 可指定文本编码."
    item \phase, path, relative_to, 6, "按指定基准计算相对路径. 不满足相对关系时通常引发 ValueError."
    item \phase, path, rename, 6, "移动或重命名这个路径指向的项目, 返回目标路径对象."
    item \phase, path, replace, 6, "移动或重命名到目标路径, 可替换已有文件或空目录."
    item \phase, path, resolve, 6, "返回整理过的绝对路径, 会尝试解析符号链接."
    item \phase, path, rglob, 6, "向下递归查找匹配通配模式的文件或目录."
    item \phase, path, rmdir, 6, "删除这个路径表示的空目录."
    item \phase, path, stat, 6, "取得路径的大小, 时间和权限等文件信息."
    item \phase, path, stem, 4, "表示最后一部分去掉最终扩展名后的名称."
    item \phase, path, suffix, 4, "表示最后一个扩展名. 例如 'report.csv' 的扩展名是 '.csv'."
    item \phase, path, suffixes, 4, "列出文件名中的扩展名部分."
    item \phase, path, touch, 6, "创建空文件, 文件已存在且允许保留时更新时间."
    item \phase, path, unlink, 6, "删除文件或符号链接. missing_ok=True 时允许路径原本就不存在."
    item \phase, path, with_name, 6, "保留目录位置, 把最后一个路径名称换成新名称."
    item \phase, path, with_suffix, 6, "返回替换最后一个扩展名后的路径对象."
    item \phase, path, write_bytes, 6, "写入字节并关闭文件. 已有文件会被覆盖."
    item \phase, path, write_text, 6, "按指定编码写入字符串并关闭文件. 已有文件会被覆盖."
.endm

.macro members_pure_path phase
    item \phase, pure_path, as_posix, 6, "返回使用正斜杠作为目录分隔符的路径字符串."
    item \phase, pure_path, is_absolute, 6, "按这个路径对象的格式判断路径是否为绝对路径."
    item \phase, pure_path, is_relative_to, 6, "检查路径文本是否处于给定路径之下."
    item \phase, pure_path, joinpath, 6, "拼接路径部分, 返回新的路径对象."
    item \phase, pure_path, match, 6, "检查路径是否匹配给定的通配模式."
    item \phase, pure_path, name, 4, "表示路径最后一部分."
    item \phase, pure_path, parent, 4, "表示从路径文本中得到的上一级目录."
    item \phase, pure_path, parents, 4, "按由近到远的顺序提供路径的各级上级目录."
    item \phase, pure_path, parts, 4, "以元组保存路径的各个组成部分."
    item \phase, pure_path, relative_to, 6, "返回相对给定基准的路径. 不满足相对关系时通常引发 ValueError."
    item \phase, pure_path, stem, 4, "表示最后一部分去掉最终扩展名后的名称."
    item \phase, pure_path, suffix, 4, "表示文件名的最后一个扩展名."
    item \phase, pure_path, suffixes, 4, "列出文件名中的扩展名部分."
    item \phase, pure_path, with_name, 6, "保留目录位置, 把最后一个路径名称换成新名称."
    item \phase, pure_path, with_suffix, 6, "返回替换最后一个扩展名后的路径对象."
.endm

.macro members_random phase
    item \phase, random, Random, 2, "创建一个有独立随机状态的伪随机数生成器."
    item \phase, random, choice, 7, "从一个非空序列随机取出一项."
    item \phase, random, choices, 7, "按给定权重有放回地抽取若干项."
    item \phase, random, gauss, 7, "从给定均值和标准差的正态分布中抽取一个值."
    item \phase, random, getrandbits, 7, "返回含给定位数的随机非负整数."
    item \phase, random, randint, 7, "从两个端点之间随机取一个整数, 两个端点均可被取到."
    item \phase, random, random, 7, "返回大于等于 0 且小于 1 的随机浮点数."
    item \phase, random, randrange, 7, "从 range 的同样取值范围内随机选一个整数."
    item \phase, random, sample, 7, "从输入序列中不放回地抽取指定数量的项目."
    item \phase, random, seed, 7, "初始化模块级生成器的随机状态. 用同一个种子便于复现实验."
    item \phase, random, shuffle, 7, "把可变序列中的元素顺序原地打乱."
    item \phase, random, uniform, 7, "从给定区间均匀抽取一个浮点值."
.endm

.macro members_random_class phase
    item \phase, random_class, choice, 6, "使用这个生成器从非空序列随机取出一项."
    item \phase, random_class, choices, 6, "使用这个生成器按给定权重有放回地抽取若干项."
    item \phase, random_class, getstate, 6, "保存这个生成器当前的内部状态, 以后可以恢复."
    item \phase, random_class, randint, 6, "从给定的整数区间抽样, 两个端点均可被取到."
    item \phase, random_class, random, 6, "返回大于等于 0 且小于 1 的随机浮点数."
    item \phase, random_class, randrange, 6, "在与 range 相同的范围内随机选择一个整数."
    item \phase, random_class, sample, 6, "使用这个生成器从输入序列中不放回抽样."
    item \phase, random_class, seed, 6, "初始化这个生成器的内部随机状态."
    item \phase, random_class, setstate, 6, "恢复先前通过 getstate 保存的内部状态."
    item \phase, random_class, shuffle, 6, "用这个生成器把可变序列中的元素顺序原地打乱."
    item \phase, random_class, uniform, 6, "从给定区间均匀抽取一个浮点值."
.endm

.macro members_re phase
    item \phase, re, ASCII, 3, "让 \\w 等指定正则类别按 ASCII 字符范围匹配."
    item \phase, re, DOTALL, 3, "允许正则里的点号匹配换行."
    item \phase, re, IGNORECASE, 3, "匹配时忽略大小写."
    item \phase, re, MULTILINE, 3, "让行首和行尾锚点也在多行文本的每一行生效."
    item \phase, re, Match, 2, "保存一次正则匹配的文本, 分组和位置."
    item \phase, re, Pattern, 2, "保存已编译的正则模式及其匹配方法."
    item \phase, re, VERBOSE, 3, "允许用普通空白和注释排版正则模式, 便于阅读."
    item \phase, re, compile, 1, "把正则表达式编译成可重复使用的模式对象."
    item \phase, re, escape, 1, "转义文本中的正则特殊字符, 便于按原样匹配."
    item \phase, re, findall, 1, "找出所有互不重叠的匹配. 捕获分组会影响结果中的项目形式."
    item \phase, re, finditer, 1, "逐个给出匹配对象, 可以读取每次匹配的位置和分组."
    item \phase, re, fullmatch, 1, "检查整个字符串是否都符合正则模式."
    item \phase, re, match, 1, "只从字符串开头尝试匹配, 成功时返回匹配对象."
    item \phase, re, search, 1, "在字符串里寻找第一处符合模式的位置, 找不到返回 None."
    item \phase, re, split, 1, "把符合模式的文本当作分隔符, 拆分成多个部分."
    item \phase, re, sub, 1, "将匹配的文本替换为给定内容, 返回更新后的字符串."
    item \phase, re, subn, 1, "执行正则替换, 同时返回替换后的字符串和替换次数."
.endm

.macro members_re_match phase
    item \phase, re_match, end, 6, "返回指定分组匹配结束的位置, 该位置本身不包含在匹配中."
    item \phase, re_match, expand, 6, "用当前匹配分组里的内容填充替换模板."
    item \phase, re_match, group, 6, "取得一个或多个捕获分组的文本. 分组 0 表示整个匹配."
    item \phase, re_match, groupdict, 6, "将命名捕获分组保存为字典."
    item \phase, re_match, groups, 6, "按顺序返回所有捕获分组的文本元组."
    item \phase, re_match, lastgroup, 4, "表示最后捕获的命名分组名称, 没有时为 None."
    item \phase, re_match, span, 6, "返回指定分组的匹配起点和结束位置组成的元组."
    item \phase, re_match, start, 6, "返回指定分组匹配开始的位置."
.endm

.macro members_re_pattern phase
    item \phase, re_pattern, findall, 6, "用这个模式找出所有互不重叠的匹配."
    item \phase, re_pattern, finditer, 6, "用这个模式逐个产生匹配对象."
    item \phase, re_pattern, flags, 4, "保存模式使用的正则选项."
    item \phase, re_pattern, fullmatch, 6, "要求给定字符串或区域完全匹配这个模式."
    item \phase, re_pattern, groupindex, 4, "将命名捕获分组名称映射到对应的编号."
    item \phase, re_pattern, groups, 4, "保存这个模式中的捕获分组数量."
    item \phase, re_pattern, match, 6, "从指定起始位置尝试匹配这个模式."
    item \phase, re_pattern, pattern, 4, "保存编译时使用的原始模式."
    item \phase, re_pattern, search, 6, "寻找符合这个模式的第一处匹配."
    item \phase, re_pattern, split, 6, "用当前模式匹配到的内容作为分隔符拆分字符串."
    item \phase, re_pattern, sub, 6, "将与当前模式匹配的文本替换为给定内容."
.endm

.macro members_statistics phase
    item \phase, statistics, NormalDist, 2, "表示正态分布, 可以计算概率或按该分布生成样本."
    item \phase, statistics, StatisticsError, 2, "统计操作不符合数据要求时使用的异常."
    item \phase, statistics, correlation, 1, "计算成对数据之间的相关系数."
    item \phase, statistics, covariance, 1, "计算两组成对数据的样本协方差."
    item \phase, statistics, fmean, 1, "先将数据转为浮点数, 再计算平均值."
    item \phase, statistics, geometric_mean, 1, "计算正数数据的几何平均值."
    item \phase, statistics, harmonic_mean, 1, "计算调和平均值. 常用于合并某些速率."
    item \phase, statistics, linear_regression, 1, "对成对数据进行简单线性拟合, 返回斜率和截距."
    item \phase, statistics, mean, 1, "计算算术平均值, 即各项总和除以项数."
    item \phase, statistics, median, 1, "计算中位数. 数据项数为偶数时, 取中间两项的平均值."
    item \phase, statistics, median_high, 1, "在数据项数为偶数时, 取中间两个值中较大的作为中位数."
    item \phase, statistics, median_low, 1, "在数据项数为偶数时, 取中间两个值中较小的作为中位数."
    item \phase, statistics, mode, 1, "返回最常出现的值. 有多个结果时返回最先遇到的一个."
    item \phase, statistics, multimode, 1, "列出所有并列最常出现的值."
    item \phase, statistics, pstdev, 1, "计算总体标准差."
    item \phase, statistics, pvariance, 1, "计算总体方差."
    item \phase, statistics, quantiles, 1, "计算把排序后的数据分成若干组的分位点."
    item \phase, statistics, stdev, 1, "计算样本标准差, 衡量数据围绕平均值的分散程度."
    item \phase, statistics, variance, 1, "计算样本方差."
.endm

.macro members_sys phase
    item \phase, sys, argv, 4, "保存命令行参数列表. 第 0 项通常是脚本名或相应的启动标识."
    item \phase, sys, executable, 4, "保存当前 Python 解释器的可执行文件路径, 无法确定时可能为空."
    item \phase, sys, exit, 1, "抛出 SystemExit, 让程序有机会执行清理后退出."
    item \phase, sys, getsizeof, 1, "返回这个对象本身占用的字节数, 通常不计它引用的其他对象."
    item \phase, sys, modules, 4, "已载入模块的名称到模块对象的映射."
    item \phase, sys, path, 4, "保存 Python 搜索模块时使用的路径列表."
    item \phase, sys, platform, 4, "保存当前系统的平台标识, 例如 Windows 通常是 'win32'."
    item \phase, sys, stderr, 4, "标准错误流, 常用于输出报错或诊断信息."
    item \phase, sys, stdin, 4, "标准输入流, 例如程序从终端读取内容所用的流."
    item \phase, sys, stdout, 4, "标准输出流, print 默认将文字写到这个流."
    item \phase, sys, version, 4, "保存当前 Python 版本和构建信息的文本."
    item \phase, sys, version_info, 4, "以可比较的结构保存 Python 版本各部分, 如主版本和次版本."
.endm

.macro members_time phase
    item \phase, time, gmtime, 1, "把时间戳转换成协调世界时的结构化时间."
    item \phase, time, localtime, 1, "把时间戳转换成系统本地时区的结构化时间."
    item \phase, time, monotonic, 1, "读取不会随系统时钟回拨而倒退的计时器, 常比较两次读数."
    item \phase, time, monotonic_ns, 1, "返回单调计时器的整数纳秒读数."
    item \phase, time, perf_counter, 1, "读取高精度计时器. 两次读数相减可得经过的秒数."
    item \phase, time, perf_counter_ns, 1, "读取高精度计时器, 返回整数纳秒数."
    item \phase, time, process_time, 1, "返回当前进程耗费的 CPU 时间, 不包括等待和休眠经过的时间."
    item \phase, time, sleep, 1, "让当前线程暂停至少给定的时间, 参数以秒为单位."
    item \phase, time, strftime, 1, "按照指定格式将结构化时间转换成字符串."
    item \phase, time, strptime, 1, "按给定格式解析时间字符串, 返回结构化时间."
    item \phase, time, time, 1, "返回从 Unix 纪元起经过的秒数, 用于读取当前时间戳."
    item \phase, time, time_ns, 1, "返回从 Unix 纪元起经过的整数纳秒数."
.endm

.macro members_requests phase
    item \phase, requests, Request, 2, "表示尚未发送的 HTTP 请求, 可由 Session 加入会话设置后发送."
    item \phase, requests, Response, 2, "封装服务器返回的状态码, 响应头和正文."
    item \phase, requests, Session, 2, "复用连接并跨请求保存 Cookie, 请求头等会话设置."
    item \phase, requests, delete, 1, "向指定 URL 发送 DELETE 请求, 返回响应对象."
    item \phase, requests, exceptions, 5, "包含 Requests 请求过程中可能出现的异常类型."
    item \phase, requests, get, 1, "向指定 URL 发送 GET 请求. 可用 params 传查询参数, timeout 限制等待."
    item \phase, requests, head, 1, "发送 HEAD 请求, 通常用来取得响应头."
    item \phase, requests, options, 1, "向服务器查询一个 URL 可用的通信选项."
    item \phase, requests, patch, 1, "发送 PATCH 请求, 通常用来局部更新资源."
    item \phase, requests, post, 1, "向指定 URL 发送 POST 请求. 可用 json 发送 JSON 数据, 或用 data 传表单或正文."
    item \phase, requests, put, 1, "发送 PUT 请求, 通常用来替换指定资源的表示."
    item \phase, requests, request, 1, "按传入的 method 和 URL 发送 HTTP 请求, 返回响应对象."
    item \phase, requests, session, 1, "创建一个 Requests 会话对象."
.endm

.macro members_requests_response phase
    item \phase, requests_response, close, 6, "释放响应所使用的连接资源, 特别适用于未读完的流式响应."
    item \phase, requests_response, content, 4, "以字节形式提供响应正文."
    item \phase, requests_response, cookies, 4, "保存响应中服务器设置的 Cookie."
    item \phase, requests_response, elapsed, 4, "记录从发送请求到解析响应头所花的时间, 不包含读完正文的时间."
    item \phase, requests_response, encoding, 4, "读取或设置将响应字节解码为 text 时使用的编码."
    item \phase, requests_response, headers, 4, "按名称访问服务器返回的响应头, 名称比较不区分大小写."
    item \phase, requests_response, history, 4, "保存重定向过程中的中间响应."
    item \phase, requests_response, iter_content, 6, "分块读取响应正文. 使用 stream=True 时可避免一次将全部内容读入内存."
    item \phase, requests_response, iter_lines, 6, "逐行读取响应正文, 适合处理流式文本."
    item \phase, requests_response, json, 6, "解析响应正文中的 JSON. 成功解析只说明正文格式有效."
    item \phase, requests_response, ok, 4, "当 raise_for_status 不会判定为 HTTP 错误时为 True, 重定向也可能为 True."
    item \phase, requests_response, raise_for_status, 6, "收到 4xx 或 5xx 响应时引发 HTTPError."
    item \phase, requests_response, reason, 4, "保存服务器响应状态码所带的原因短语."
    item \phase, requests_response, status_code, 4, "保存整数 HTTP 状态码, 如 200, 404 或 503."
    item \phase, requests_response, text, 4, "以字符串形式提供解码后的响应正文."
    item \phase, requests_response, url, 4, "保存这个响应对应的 URL."
.endm

.macro members_requests_session phase
    item \phase, requests_session, auth, 4, "会话请求默认使用的认证设置."
    item \phase, requests_session, close, 6, "关闭会话适配器, 释放连接池中的资源."
    item \phase, requests_session, cookies, 4, "保存并跨请求复用的会话 Cookie."
    item \phase, requests_session, delete, 6, "使用这个会话发送 DELETE 请求."
    item \phase, requests_session, get, 6, "使用这个会话发送 GET 请求, 复用其 Cookie 和连接设置."
    item \phase, requests_session, headers, 4, "会话后续请求默认携带的请求头."
    item \phase, requests_session, mount, 6, "让一个 URL 前缀使用指定的传输适配器."
    item \phase, requests_session, patch, 6, "使用这个会话发送 PATCH 请求."
    item \phase, requests_session, post, 6, "使用这个会话发送 POST 请求, 可通过 json 传入 JSON 数据."
    item \phase, requests_session, prepare_request, 6, "把会话默认设置应用到一个 Request, 生成可发送的请求对象."
    item \phase, requests_session, put, 6, "使用这个会话发送 PUT 请求."
    item \phase, requests_session, request, 6, "使用会话默认配置按指定方法和 URL 发送请求."
    item \phase, requests_session, send, 6, "发送已经准备好的 PreparedRequest 对象."
.endm

.macro members_requests_exceptions phase
    item \phase, requests_exceptions, ConnectTimeout, 2, "建立连接等待超时."
    item \phase, requests_exceptions, ConnectionError, 2, "建立连接或维持连接时发生错误."
    item \phase, requests_exceptions, HTTPError, 2, "raise_for_status 发现响应状态码为 4xx 或 5xx 时引发的异常."
    item \phase, requests_exceptions, JSONDecodeError, 2, "响应正文无法按 JSON 解析."
    item \phase, requests_exceptions, ReadTimeout, 2, "在读取等待期限内未收到所需的服务器数据."
    item \phase, requests_exceptions, RequestException, 2, "Requests 请求异常的基类."
    item \phase, requests_exceptions, Timeout, 2, "连接或读取等待超时的共同基类."
    item \phase, requests_exceptions, TooManyRedirects, 2, "重定向次数超过允许范围."
.endm

.macro members_requests_models phase
    item \phase, requests_models, PreparedRequest, 2, "保存已经构造好的 HTTP 请求, 供会话发送."
    item \phase, requests_models, Request, 2, "表示尚未按会话配置准备的 HTTP 请求."
    item \phase, requests_models, Response, 2, "封装服务器响应的状态码, 响应头和正文."
.endm

.macro members_requests_sessions phase
    item \phase, requests_sessions, Session, 2, "创建用于跨请求复用连接和会话设置的对象."
    item \phase, requests_sessions, session, 1, "创建一个 Requests 会话对象."
.endm

.macro members_httpx phase
    item \phase, httpx, AsyncClient, 2, "可在异步代码里复用连接的客户端, 通常与 async with 一起使用."
    item \phase, httpx, Client, 2, "可跨多个同步 HTTP 请求复用连接和默认配置的客户端."
    item \phase, httpx, HTTPError, 2, "HTTPX 中 HTTP 请求错误和响应状态异常的共同基类."
    item \phase, httpx, HTTPStatusError, 2, "raise_for_status 发现响应状态码不表示成功时引发的异常."
    item \phase, httpx, Limits, 2, "用于设置连接池连接数量和空闲回收等限制."
    item \phase, httpx, Request, 2, "表示一个 HTTP 请求, 包含请求方法, URL, 请求头和正文."
    item \phase, httpx, RequestError, 2, "发送请求过程中遇到问题时使用的异常基类."
    item \phase, httpx, Response, 2, "表示一个 HTTP 响应, 可读取状态码, 响应头或正文."
    item \phase, httpx, Timeout, 2, "分别配置连接, 读取, 写入或连接池等待的超时."
    item \phase, httpx, TimeoutException, 2, "HTTPX 中各类等待超时异常的共同基类."
    item \phase, httpx, URL, 2, "用结构化对象表示 URL, 可读取协议, 主机, 路径等部分."
    item \phase, httpx, delete, 1, "用同步方式向指定 URL 发送 DELETE 请求."
    item \phase, httpx, get, 1, "用同步方式发送 GET 请求. 可用 params 设置查询参数, 用 timeout 控制等待."
    item \phase, httpx, patch, 1, "用同步方式向指定 URL 发送 PATCH 请求."
    item \phase, httpx, post, 1, "用同步方式发送 POST 请求. 可用 json 发送 JSON 数据."
    item \phase, httpx, put, 1, "用同步方式向指定 URL 发送 PUT 请求."
    item \phase, httpx, request, 1, "按指定方法同步发送 HTTP 请求, 返回响应对象."
    item \phase, httpx, stream, 1, "在上下文管理器里处理同步流式响应, 按需读取正文."
.endm

.macro members_httpx_client phase
    item \phase, httpx_client, base_url, 4, "客户端构建相对请求 URL 时使用的基准地址."
    item \phase, httpx_client, build_request, 6, "合并这个客户端的默认配置, 创建尚未发送的请求."
    item \phase, httpx_client, close, 6, "关闭客户端并释放底层连接资源."
    item \phase, httpx_client, cookies, 4, "客户端跨请求保存和使用的 Cookie."
    item \phase, httpx_client, delete, 6, "通过此客户端发送同步 DELETE 请求."
    item \phase, httpx_client, get, 6, "通过此客户端发送同步 GET 请求并复用已有连接."
    item \phase, httpx_client, headers, 4, "客户端后续请求默认使用的请求头."
    item \phase, httpx_client, patch, 6, "通过此客户端发送同步 PATCH 请求."
    item \phase, httpx_client, post, 6, "通过此客户端发送同步 POST 请求."
    item \phase, httpx_client, put, 6, "通过此客户端发送同步 PUT 请求."
    item \phase, httpx_client, request, 6, "通过此客户端同步发送指定方法的 HTTP 请求."
    item \phase, httpx_client, send, 6, "同步发送已构造的请求对象."
    item \phase, httpx_client, stream, 6, "打开同步流式响应的上下文管理器."
    item \phase, httpx_client, timeout, 4, "客户端默认采用的超时配置."
.endm

.macro members_httpx_async phase
    item \phase, httpx_async, aclose, 6, "异步关闭客户端并释放连接资源, 使用 await 等待完成."
    item \phase, httpx_async, base_url, 4, "构建相对请求 URL 时使用的基准地址."
    item \phase, httpx_async, build_request, 6, "合并客户端默认配置, 创建尚未发送的请求对象."
    item \phase, httpx_async, delete, 6, "异步发送 DELETE 请求, 需要 await 取得响应."
    item \phase, httpx_async, get, 6, "异步发送 GET 请求, 需要 await 取得响应."
    item \phase, httpx_async, headers, 4, "客户端后续请求默认使用的请求头."
    item \phase, httpx_async, patch, 6, "异步发送 PATCH 请求, 需要 await 取得响应."
    item \phase, httpx_async, post, 6, "异步发送 POST 请求, 需要 await 取得响应."
    item \phase, httpx_async, put, 6, "异步发送 PUT 请求, 需要 await 取得响应."
    item \phase, httpx_async, request, 6, "按指定请求方法异步发送 HTTP 请求."
    item \phase, httpx_async, send, 6, "异步发送已构造的请求对象."
    item \phase, httpx_async, stream, 6, "通过 async with 打开异步流式响应并按需读取正文."
.endm

.macro members_httpx_response phase
    item \phase, httpx_response, aclose, 6, "异步关闭响应流并释放连接资源."
    item \phase, httpx_response, aiter_bytes, 6, "异步逐块读取解码传输压缩后的响应字节."
    item \phase, httpx_response, aiter_lines, 6, "异步逐行读取解码后的响应文字."
    item \phase, httpx_response, aread, 6, "异步读取完整响应正文, 返回字节数据."
    item \phase, httpx_response, close, 6, "同步关闭响应流并释放连接资源."
    item \phase, httpx_response, content, 4, "返回已读取的响应正文字节."
    item \phase, httpx_response, headers, 4, "包含服务器返回的响应头."
    item \phase, httpx_response, is_success, 4, "检查响应状态码是否在 200 到 299 之间."
    item \phase, httpx_response, iter_bytes, 6, "同步逐块读取解码传输压缩后的响应字节."
    item \phase, httpx_response, iter_lines, 6, "同步逐行读取解码后的响应文字."
    item \phase, httpx_response, json, 6, "读取已取得的响应正文并解析 JSON 数据."
    item \phase, httpx_response, raise_for_status, 6, "状态码不在 2xx 范围内时引发 HTTPStatusError."
    item \phase, httpx_response, read, 6, "同步读取完整响应正文, 返回字节数据."
    item \phase, httpx_response, status_code, 4, "保存 HTTP 响应的整数状态码."
    item \phase, httpx_response, text, 4, "返回已经解码成字符串的响应正文."
    item \phase, httpx_response, url, 4, "保存响应所对应请求的 URL."
.endm

.macro members_numpy phase
    item \phase, numpy, abs, 7, "逐元素计算绝对值."
    item \phase, numpy, absolute, 7, "逐元素计算绝对值."
    item \phase, numpy, add, 7, "将两个输入逐元素相加, 支持兼容形状的广播运算."
    item \phase, numpy, all, 1, "沿指定轴检查各元素是否全为真."
    item \phase, numpy, any, 1, "沿指定轴检查是否至少有一个元素为真."
    item \phase, numpy, arange, 1, "按给定步长生成一维数值数组. 通常不包含结束值."
    item \phase, numpy, argmax, 1, "返回最大值第一次出现的索引. 可指定沿哪个轴查找."
    item \phase, numpy, argmin, 1, "返回最小值第一次出现的索引. 可指定沿哪个轴查找."
    item \phase, numpy, argsort, 1, "返回按排序顺序访问数组所需的索引."
    item \phase, numpy, array, 1, "根据输入数据创建 NumPy 数组. dtype 可指定元素类型."
    item \phase, numpy, asarray, 1, "将输入变成 NumPy 数组, 已有兼容数组时可复用原有数据."
    item \phase, numpy, clip, 1, "把数组元素限制在指定上下界内."
    item \phase, numpy, concatenate, 1, "沿一个已有的轴拼接多个数组."
    item \phase, numpy, cos, 7, "逐元素计算余弦, 输入角度按弧度解释."
    item \phase, numpy, diff, 1, "按指定轴计算相邻元素的差."
    item \phase, numpy, divide, 7, "逐元素相除, 支持兼容形状的广播运算."
    item \phase, numpy, dot, 1, "计算点积或按输入维度匹配的乘积. 二维数组时为矩阵乘法."
    item \phase, numpy, dtype, 2, "描述数组元素存储类型, 例如 64 位浮点数."
    item \phase, numpy, empty, 1, "分配指定形状的数组. 一般数值元素未经初始化, 读取前需要赋值."
    item \phase, numpy, exp, 7, "逐元素计算自然常数 e 的指定次幂."
    item \phase, numpy, eye, 1, "创建二维数组, 指定对角线元素为 1, 其余为 0."
    item \phase, numpy, float32, 2, "32 位浮点数类型, 可作为数组的 dtype."
    item \phase, numpy, float64, 2, "64 位浮点数类型, 可作为数组的 dtype."
    item \phase, numpy, full, 1, "创建指定形状的数组, 用给定值填充各元素."
    item \phase, numpy, hstack, 1, "按水平方向堆叠数组. 二维数组通常沿列方向扩展."
    item \phase, numpy, inf, 3, "表示浮点正无穷."
    item \phase, numpy, int32, 2, "32 位有符号整数类型."
    item \phase, numpy, int64, 2, "64 位有符号整数类型."
    item \phase, numpy, isclose, 1, "按容差逐元素比较两个值是否足够接近."
    item \phase, numpy, isfinite, 7, "逐元素检查是否为有限数值."
    item \phase, numpy, isnan, 7, "逐元素检查是否为 NaN."
    item \phase, numpy, linalg, 5, "包含矩阵乘法相关工具, 线性方程求解和矩阵分解等函数."
    item \phase, numpy, linspace, 1, "在指定区间生成固定数量的等距样本, 默认包含两端."
    item \phase, numpy, load, 1, "打开可读取的 .npy 或 .npz 等 NumPy 数据文件."
    item \phase, numpy, loadtxt, 1, "从分隔文本读取格式一致的数据并生成数组."
    item \phase, numpy, log, 7, "逐元素计算自然对数."
    item \phase, numpy, matmul, 7, "按矩阵乘法规则相乘, 可对成组矩阵逐批运算."
    item \phase, numpy, max, 1, "返回指定轴上各组的最大值, 或取整个数组的最大值."
    item \phase, numpy, mean, 1, "计算算术平均值, 可以指定沿哪个轴计算."
    item \phase, numpy, median, 1, "计算中位数, 可以指定沿哪个轴计算."
    item \phase, numpy, min, 1, "返回指定轴上各组的最小值, 或取整个数组的最小值."
    item \phase, numpy, multiply, 7, "将两个输入逐元素相乘, 支持兼容形状的广播运算."
    item \phase, numpy, nan, 3, "表示浮点的非数值, 可用 isnan 检查."
    item \phase, numpy, nanmean, 1, "跳过 NaN 后计算算术平均值."
    item \phase, numpy, ndarray, 2, "表示有固定元素类型的多维数组."
    item \phase, numpy, nonzero, 1, "返回各轴上非零元素的坐标索引数组."
    item \phase, numpy, ones, 1, "创建指定形状且元素全为 1 的数组."
    item \phase, numpy, percentile, 1, "计算 0 到 100 标度下的百分位数."
    item \phase, numpy, quantile, 1, "计算 0 到 1 标度下的分位数."
    item \phase, numpy, random, 5, "提供伪随机数生成和概率分布抽样工具."
    item \phase, numpy, reshape, 1, "改变数组形状而保持元素数, 可能返回视图或副本."
    item \phase, numpy, save, 1, "把数组保存成 NumPy 的 .npy 数据文件."
    item \phase, numpy, savetxt, 1, "把一维或二维数组写成文本文件."
    item \phase, numpy, sin, 7, "逐元素计算正弦, 输入角度按弧度解释."
    item \phase, numpy, sort, 1, "返回排序后的数组副本, 可指定排序轴."
    item \phase, numpy, split, 1, "沿一个已有的轴把数组拆成多段."
    item \phase, numpy, sqrt, 7, "逐元素计算平方根."
    item \phase, numpy, stack, 1, "在新添加的轴上堆叠形状相同的数组."
    item \phase, numpy, std, 1, "计算标准差. 可按轴计算, ddof 可调整分母."
    item \phase, numpy, subtract, 7, "将两个输入逐元素相减, 支持兼容形状的广播运算."
    item \phase, numpy, sum, 1, "对数组元素求和, 可以按指定轴汇总."
    item \phase, numpy, transpose, 1, "重新排列数组的轴. 二维数组默认交换行和列."
    item \phase, numpy, unique, 1, "取出不重复的值, 也可要求同时返回计数或索引."
    item \phase, numpy, var, 1, "计算方差, 可以按轴汇总."
    item \phase, numpy, vstack, 1, "按垂直方向堆叠数组. 二维数组通常沿行方向扩展."
    item \phase, numpy, where, 1, "按布尔条件逐项在两个输入之间选值. 只传条件时返回符合条件的位置."
    item \phase, numpy, zeros, 1, "创建指定形状且所有元素为 0 的数组."
.endm

.macro members_ndarray phase
    item \phase, ndarray, T, 4, "提供默认转置结果. 二维情况相当于交换行和列."
    item \phase, ndarray, astype, 6, "按指定元素类型转换数组. 默认返回副本."
    item \phase, ndarray, copy, 6, "创建这个数组的独立副本."
    item \phase, ndarray, dtype, 4, "保存数组元素的类型信息."
    item \phase, ndarray, fill, 6, "原地用同一个值填充数组元素."
    item \phase, ndarray, flatten, 6, "把数组展平为一维数组副本."
    item \phase, ndarray, max, 6, "在这个数组中求最大值, 可以指定轴."
    item \phase, ndarray, mean, 6, "计算这个数组的算术平均值, 可以指定轴."
    item \phase, ndarray, min, 6, "在这个数组中求最小值, 可以指定轴."
    item \phase, ndarray, ndim, 4, "保存数组的维数, 即有几个轴."
    item \phase, ndarray, ravel, 6, "把数组展平为一维, 能共享原数据时通常不会复制."
    item \phase, ndarray, reshape, 6, "给数组改形, 需要保持元素总数."
    item \phase, ndarray, shape, 4, "保存各轴长度组成的元组."
    item \phase, ndarray, size, 4, "保存数组中元素的总数."
    item \phase, ndarray, sort, 6, "沿指定轴原地排序这个数组."
    item \phase, ndarray, std, 6, "计算数组标准差, 可以指定沿哪个轴汇总."
    item \phase, ndarray, sum, 6, "把数组的全部元素或指定轴上的元素相加."
    item \phase, ndarray, tolist, 6, "把数组转换成普通 Python 列表或对应的嵌套结构. 零维数组会得到一个值."
    item \phase, ndarray, transpose, 6, "重新排列这个数组的轴."
.endm

.macro members_linalg phase
    item \phase, linalg, det, 1, "计算方阵的行列式."
    item \phase, linalg, eig, 1, "计算方阵的特征值及对应的右特征向量."
    item \phase, linalg, inv, 1, "计算可逆方阵的逆矩阵."
    item \phase, linalg, lstsq, 1, "求使线性方程误差尽量小的最小二乘解."
    item \phase, linalg, matrix_rank, 1, "根据矩阵的奇异值和容差判断其秩."
    item \phase, linalg, norm, 1, "计算向量或矩阵的范数. ord 可指定计算方式."
    item \phase, linalg, solve, 1, "求解系数矩阵为可逆方阵的线性方程组."
    item \phase, linalg, svd, 1, "进行奇异值分解, 把矩阵分解为奇异值及相应矩阵."
.endm

.macro members_numpy_random phase
    item \phase, numpy_random, Generator, 2, "提供有独立状态的随机数生成和抽样接口."
    item \phase, numpy_random, choice, 1, "使用模块级生成器从一维数据抽样. 可以设置是否放回."
    item \phase, numpy_random, default_rng, 1, "创建 NumPy 随机数生成器. 可传入种子复现实验."
    item \phase, numpy_random, normal, 1, "使用模块级生成器从正态分布抽样."
    item \phase, numpy_random, randint, 1, "从指定整数区间抽样, 默认不包含上端点."
    item \phase, numpy_random, random, 1, "使用模块级生成器产生大于等于 0 且小于 1 的浮点数."
    item \phase, numpy_random, seed, 1, "重置旧式模块级随机生成器的种子."
.endm

.macro members_numpy_generator phase
    item \phase, numpy_generator, choice, 6, "使用这个生成器抽样. replace=False 表示不放回."
    item \phase, numpy_generator, integers, 6, "从指定整数范围抽样. 默认不包含上端点."
    item \phase, numpy_generator, normal, 6, "按给定均值和标准差从正态分布抽样."
    item \phase, numpy_generator, permutation, 6, "以随机顺序返回输入数据的副本或给定整数以内的排列."
    item \phase, numpy_generator, random, 6, "返回大于等于 0 且小于 1 的随机浮点值."
    item \phase, numpy_generator, shuffle, 6, "沿指定轴原地打乱输入数据."
    item \phase, numpy_generator, uniform, 6, "从给定区间采样均匀分布的浮点值."
.endm

.macro members_pandas phase
    item \phase, pandas, DataFrame, 2, "具有行标签和列名的二维表格, 各列可以使用不同数据类型."
    item \phase, pandas, Index, 2, "表示表格或序列上的标签索引."
    item \phase, pandas, NA, 3, "用于多种可空数据类型的缺失值标记."
    item \phase, pandas, Series, 2, "带索引的一维数据序列."
    item \phase, pandas, Timestamp, 2, "表示单个日期时间值, 可以附带时区."
    item \phase, pandas, concat, 1, "按行或列拼接多个表格或序列, 可控制索引处理方式."
    item \phase, pandas, crosstab, 1, "根据一组或多组类别统计交叉频数表."
    item \phase, pandas, cut, 1, "按给定箱边界或箱数把连续数据分组."
    item \phase, pandas, date_range, 1, "按指定时间频率生成一段日期时间索引."
    item \phase, pandas, get_dummies, 1, "把类别值编码为一组表示该类别是否出现的列."
    item \phase, pandas, isna, 1, "检查数据中的缺失值."
    item \phase, pandas, merge, 1, "按匹配的键连接两个表格, 可选择内连接, 左连接等规则."
    item \phase, pandas, notna, 1, "检查某个值或各数据位置是否存在有效值."
    item \phase, pandas, pivot_table, 1, "按行列类别重组表格并对重复组汇总."
    item \phase, pandas, read_csv, 1, "读取 CSV 或其他分隔文本, 返回数据表格. sep 可指定分隔符."
    item \phase, pandas, read_excel, 1, "读取 Excel 工作簿中的一个或多个表, 可指定表名."
    item \phase, pandas, read_json, 1, "根据 JSON 文件或流创建表格或序列."
    item \phase, pandas, read_parquet, 1, "读取 Parquet 列式数据文件并返回数据表格."
    item \phase, pandas, read_table, 1, "读取分隔表格数据, 默认按制表符分列."
    item \phase, pandas, to_datetime, 1, "把日期文本, 数值时间或一组日期值转换为日期时间数据."
    item \phase, pandas, to_numeric, 1, "把输入转换为数值. errors='coerce' 时无法转换的项目设为缺失值."
    item \phase, pandas, to_timedelta, 1, "把输入转换为一段时长, 单位可用 unit 指定."
.endm

.macro members_dataframe phase
    item \phase, dataframe, T, 4, "提供表格的转置结果, 即交换行与列."
    item \phase, dataframe, agg, 6, "对表格指定轴调用一个或多个汇总函数."
    item \phase, dataframe, apply, 6, "沿每列或每行应用一个函数, axis 用来决定方向."
    item \phase, dataframe, assign, 6, "返回包含新增或替换列的表格."
    item \phase, dataframe, astype, 6, "把指定列或整张表转换为给定数据类型."
    item \phase, dataframe, columns, 4, "保存这个表格的列标签."
    item \phase, dataframe, copy, 6, "复制数据表. deep 可控制是否复制底层数据."
    item \phase, dataframe, describe, 6, "生成计数, 均值, 分位数等描述统计, 具体项目随数据类型变化."
    item \phase, dataframe, drop, 6, "按标签移除指定的行或列."
    item \phase, dataframe, drop_duplicates, 6, "去掉重复的数据行, 可指定用哪些列判重."
    item \phase, dataframe, dropna, 6, "按指定条件去掉含缺失值的行或列."
    item \phase, dataframe, dtypes, 4, "按列列出当前数据类型."
    item \phase, dataframe, empty, 4, "检查表格是否含有长度为零的轴. 全是缺失值的表也可以不是空表."
    item \phase, dataframe, fillna, 6, "使用给定值填补缺失位置."
    item \phase, dataframe, groupby, 6, "按一列或多列的键对行分组, 便于每组汇总或变换."
    item \phase, dataframe, head, 6, "返回表格前几行, 默认前 5 行."
    item \phase, dataframe, iloc, 4, "用整数位置选择表格的行或列."
    item \phase, dataframe, index, 4, "保存这个表格的行标签."
    item \phase, dataframe, info, 6, "输出列名, 类型, 非空计数等表格概况."
    item \phase, dataframe, isna, 6, "返回同样形状的布尔表, 标记各位置是否缺失."
    item \phase, dataframe, itertuples, 6, "逐行产生元组, 可选择是否把行索引放入元组."
    item \phase, dataframe, loc, 4, "按行和列的标签或布尔条件选择数据."
    item \phase, dataframe, mean, 6, "按指定轴计算平均值. 默认跳过缺失值."
    item \phase, dataframe, merge, 6, "使用共同键把这个表与另一个表连接起来."
    item \phase, dataframe, pivot, 6, "用指定列的值作为新的行列标签, 要求各目标位置没有重复值."
    item \phase, dataframe, query, 6, "用表达式筛选满足条件的行."
    item \phase, dataframe, rename, 6, "替换指定的行标签或列名."
    item \phase, dataframe, reset_index, 6, "恢复默认整数行索引. 可保留原索引为一列, 也可丢弃."
    item \phase, dataframe, set_index, 6, "用指定列或序列作为新的行标签."
    item \phase, dataframe, shape, 4, "保存表格的 (行数, 列数)."
    item \phase, dataframe, sort_index, 6, "按指定轴的标签排序."
    item \phase, dataframe, sort_values, 6, "按选定列的值对行排序, 也可指定其他排序轴."
    item \phase, dataframe, sum, 6, "沿指定轴求和, 默认跳过缺失值."
    item \phase, dataframe, tail, 6, "返回表格最后几行, 默认最后 5 行."
    item \phase, dataframe, to_csv, 6, "把表格写为分隔文本. 不传目标文件时返回文本."
    item \phase, dataframe, to_dict, 6, "把表格转换成字典. orient 决定键和值的排列方式."
    item \phase, dataframe, to_excel, 6, "把表格写入 Excel 工作表."
    item \phase, dataframe, to_json, 6, "把表格转换为 JSON. 可直接写文件或获得字符串."
    item \phase, dataframe, to_numpy, 6, "将表格的数据转换为 NumPy 数组, 不包含索引或列标签."
    item \phase, dataframe, value_counts, 6, "统计不同的数据行组合各出现了多少次."
.endm

.macro members_series phase
    item \phase, series, apply, 6, "把函数应用到这个序列的值, 具体返回类型由函数结果决定."
    item \phase, series, astype, 6, "把序列转换为指定数据类型."
    item \phase, series, count, 6, "统计这个序列中不是缺失值的项目数."
    item \phase, series, dropna, 6, "删除序列中的缺失值."
    item \phase, series, dtype, 4, "保存序列的数据类型."
    item \phase, series, fillna, 6, "用给定值填补序列中的缺失位置."
    item \phase, series, head, 6, "返回序列的前几项, 默认前 5 项."
    item \phase, series, iloc, 4, "按整数位置访问序列中的值."
    item \phase, series, index, 4, "保存序列中每项数据的标签."
    item \phase, series, isna, 6, "把序列中的每项标记为缺失或有效."
    item \phase, series, loc, 4, "按索引标签或布尔条件读取序列的值."
    item \phase, series, map, 6, "根据函数或映射替换每个序列值."
    item \phase, series, mean, 6, "计算序列的算术平均值. 默认跳过缺失值."
    item \phase, series, name, 4, "读取或设置序列名称."
    item \phase, series, replace, 6, "把指定旧值换成新值."
    item \phase, series, sort_values, 6, "按序列值排序, 可指定升降序和缺失值的位置."
    item \phase, series, str, 4, "提供批量执行字符串操作的接口."
    item \phase, series, sum, 6, "把序列中的值相加, 默认跳过缺失值."
    item \phase, series, to_list, 6, "将序列的值转换为普通 Python 列表."
    item \phase, series, to_numpy, 6, "将序列的数据转换为 NumPy 数组, 不包含索引."
    item \phase, series, unique, 6, "按首次出现的顺序返回不重复的值."
    item \phase, series, value_counts, 6, "统计各个取值出现的次数, 默认不算缺失值."
.endm

.macro members_matplotlib phase
    item \phase, matplotlib, axes, 5, "包含 Matplotlib 坐标区类和绘图方法."
    item \phase, matplotlib, figure, 5, "包含完整图形类及相关的布局工具."
    item \phase, matplotlib, pyplot, 5, "提供便于快速建图和绘图的接口, 常见导入别名是 plt."
    item \phase, matplotlib, rcParams, 4, "包含字体, 颜色等各项绘图默认配置的映射."
    item \phase, matplotlib, rc_context, 1, "在一个 with 区块内临时修改默认绘图配置."
    item \phase, matplotlib, use, 1, "设置 Matplotlib 使用的绘图后端."
.endm

.macro members_matplotlib_axes phase
    item \phase, matplotlib_axes, Axes, 2, "表示一个有独立坐标和刻度的绘图区, 提供 plot, scatter 等方法."
.endm

.macro members_matplotlib_figure phase
    item \phase, matplotlib_figure, Figure, 2, "表示可保存或显示的整张图形, 可以容纳多个坐标区."
.endm

.macro members_pyplot phase
    item \phase, pyplot, bar, 1, "绘制竖直柱状图. x 是位置, height 是各柱高度."
    item \phase, pyplot, barh, 1, "绘制水平柱状图. y 是位置, width 是各柱宽度."
    item \phase, pyplot, boxplot, 1, "用箱线图显示中位数, 四分位和离群值等信息."
    item \phase, pyplot, close, 1, "关闭指定图形并从 pyplot 的图形列表移除."
    item \phase, pyplot, colorbar, 1, "为使用颜色表示数值的图形添加颜色刻度条."
    item \phase, pyplot, errorbar, 1, "绘制数据点或线, 并加上表示误差范围的线段."
    item \phase, pyplot, figure, 1, "新建或切换到一个图形, 可设置尺寸和 DPI."
    item \phase, pyplot, fill_between, 1, "为两条曲线之间的区域填充颜色."
    item \phase, pyplot, gca, 1, "取得当前坐标区. 当前图没有坐标区时会创建一个."
    item \phase, pyplot, gcf, 1, "取得当前图形. 没有当前图时会创建一个."
    item \phase, pyplot, grid, 1, "控制当前坐标区的网格线显示."
    item \phase, pyplot, hist, 1, "按区间统计数值分布并绘制直方图."
    item \phase, pyplot, imshow, 1, "把二维或三维数组显示为图像."
    item \phase, pyplot, legend, 1, "显示用于识别各条线或各组数据的图例."
    item \phase, pyplot, pie, 1, "按数值比例绘制饼图."
    item \phase, pyplot, plot, 1, "绘制折线或带标记的数据点. 常用形式是 plot(x, y)."
    item \phase, pyplot, savefig, 1, "把当前图形保存到文件. 可用 dpi 和 format 调整输出."
    item \phase, pyplot, scatter, 1, "绘制散点图, 可分别设置各点大小和颜色."
    item \phase, pyplot, show, 1, "显示已经打开的图形窗口."
    item \phase, pyplot, subplot, 1, "在当前图形中创建或选中某个子图坐标区."
    item \phase, pyplot, subplots, 1, "新建图形和一组坐标区, 通常写成 fig, ax = subplots()."
    item \phase, pyplot, tight_layout, 1, "调整子图间距, 尽量减少标签和标题之间的重叠."
    item \phase, pyplot, title, 1, "设置当前坐标区的标题."
    item \phase, pyplot, xlabel, 1, "设置横坐标的标签文字."
    item \phase, pyplot, xlim, 1, "读取或设置横坐标显示的数值范围."
    item \phase, pyplot, xticks, 1, "读取或设置横坐标上的刻度位置和标签."
    item \phase, pyplot, ylabel, 1, "设置纵坐标的标签文字."
    item \phase, pyplot, ylim, 1, "读取或设置纵坐标显示的数值范围."
    item \phase, pyplot, yticks, 1, "读取或设置纵坐标上的刻度位置和标签."
.endm

.macro members_axes phase
    item \phase, axes, annotate, 6, "在指定坐标附近添加文字说明, 也可用箭头指向数据位置."
    item \phase, axes, bar, 6, "在这个坐标区绘制竖直柱状图."
    item \phase, axes, barh, 6, "在这个坐标区绘制水平柱状图."
    item \phase, axes, clear, 6, "清除这个坐标区已经画出的对象和现有坐标设置."
    item \phase, axes, errorbar, 6, "在这个坐标区绘制带误差范围的数据点或线."
    item \phase, axes, grid, 6, "控制这个坐标区的网格线."
    item \phase, axes, hist, 6, "在这个坐标区计算并绘制直方图."
    item \phase, axes, imshow, 6, "将规则栅格数据作为图像画到这个坐标区."
    item \phase, axes, legend, 6, "为这个坐标区的绘图对象添加图例."
    item \phase, axes, plot, 6, "在这个坐标区绘制折线或带标记的数据点."
    item \phase, axes, scatter, 6, "在这个坐标区绘制散点图."
    item \phase, axes, set_title, 6, "设置这个坐标区的标题."
    item \phase, axes, set_xlabel, 6, "设置这个坐标区的横轴标签."
    item \phase, axes, set_xlim, 6, "设置这个坐标区横轴的显示范围."
    item \phase, axes, set_ylabel, 6, "设置这个坐标区的纵轴标签."
    item \phase, axes, set_ylim, 6, "设置这个坐标区纵轴的显示范围."
    item \phase, axes, text, 6, "在这块坐标区中的指定位置添加文字."
.endm

.macro members_figure phase
    item \phase, figure, add_subplot, 6, "在这个图形中添加一个子图坐标区."
    item \phase, figure, axes, 4, "保存当前图形已添加的各个坐标区."
    item \phase, figure, colorbar, 6, "为此图形中的颜色映射对象添加颜色刻度条."
    item \phase, figure, savefig, 6, "把这个图形保存到文件或可写对象."
    item \phase, figure, subplots, 6, "在这个图形中创建一组子图坐标区."
    item \phase, figure, suptitle, 6, "设置整个图形的总标题."
    item \phase, figure, tight_layout, 6, "根据标题和刻度标签等内容调整子图间距."
.endm

# Scope keys are also sorted bytewise, including re-export lookup paths.
.macro all_scopes phase
    scope \phase, collections, "collections", "提供计数器, 双端队列和其他容器类型."
    scope \phase, counter, "collections.Counter", "按元素保存次数的计数器, 可以像字典一样查询次数."
    scope \phase, deque, "collections.deque", "可从两端加入和移除项目的队列."
    scope \phase, csv, "csv", "读写逗号或其他字符分隔的表格文件."
    scope \phase, csv_reader, "csv.DictReader", "把 CSV 记录逐条读成字典的读取器."
    scope \phase, csv_writer, "csv.DictWriter", "按列名把字典逐条写成 CSV 的写入器."
    scope \phase, datetime, "datetime", "创建并处理日期, 时刻, 时区和时间差."
    scope \phase, date, "datetime.date", "表示一年中的某一天, 包含年, 月和日."
    scope \phase, datetime_class, "datetime.datetime", "表示带日期的时刻, 可同时保存时区."
    scope \phase, timedelta, "datetime.timedelta", "表示两次日期时间之间的时长."
    scope \phase, functools, "functools", "提供函数包装, 参数绑定和结果缓存等工具."
    scope \phase, httpx, "httpx", "发送同步或异步 HTTP 请求的第三方库."
    scope \phase, httpx_async, "httpx.AsyncClient", "可复用连接的异步 HTTP 客户端."
    scope \phase, httpx_client, "httpx.Client", "可复用连接的同步 HTTP 客户端."
    scope \phase, httpx_response, "httpx.Response", "HTTPX 返回的响应, 包含状态码, 响应头和正文."
    scope \phase, itertools, "itertools", "提供按组合, 筛选或累计规则产生数据的迭代工具."
    scope \phase, chain, "itertools.chain", "把不同输入接起来, 依次遍历各自的内容."
    scope \phase, json, "json", "在 JSON 文本和 Python 数据之间转换."
    scope \phase, math, "math", "提供实数数学运算和圆周率等常数."
    scope \phase, matplotlib, "matplotlib", "在 Python 中创建统计图, 科学图和其他可视化的第三方库."
    scope \phase, matplotlib_axes, "matplotlib.axes", "包含 Matplotlib 坐标区的定义."
    scope \phase, axes, "matplotlib.axes.Axes", "图形里有独立刻度和标签的一块绘图区域."
    scope \phase, matplotlib_figure, "matplotlib.figure", "包含 Matplotlib 完整图形的定义."
    scope \phase, figure, "matplotlib.figure.Figure", "保存一个或多个坐标区的完整图形."
    scope \phase, pyplot, "matplotlib.pyplot", "管理当前图形和坐标区, 提供便于直接绘图的函数."
    scope \phase, numpy, "numpy", "提供多维数组, 数值计算, 随机抽样和线性代数的第三方库."
    scope \phase, linalg, "numpy.linalg", "NumPy 的线性代数工具, 用于求解方程, 计算矩阵分解等."
    scope \phase, ndarray, "numpy.ndarray", "有固定元素类型和形状的 NumPy 多维数组."
    scope \phase, numpy_random, "numpy.random", "提供 NumPy 的伪随机数生成器和抽样函数."
    scope \phase, numpy_generator, "numpy.random.Generator", "具有独立随机状态的 NumPy 生成器."
    scope \phase, os, "os", "提供目录, 文件信息, 环境变量等操作系统功能."
    scope \phase, os_path, "os.path", "按当前系统的规则处理路径文本和查询文件信息."
    scope \phase, pandas, "pandas", "读取, 整理, 分析和输出表格数据的第三方库."
    scope \phase, dataframe, "pandas.DataFrame", "有行标签和列标签的二维表格."
    scope \phase, series, "pandas.Series", "带索引标签的一维数据序列."
    scope \phase, pathlib, "pathlib", "使用路径对象操作文件名, 目录和本地文件."
    scope \phase, path, "pathlib.Path", "表示实际文件系统路径, 支持文件和目录操作."
    alias_scope \phase, posix_path, path, "pathlib.PosixPath"
    scope \phase, pure_path, "pathlib.PurePath", "只处理路径格式和文本, 无需访问文件系统."
    alias_scope \phase, pure_posix_path, pure_path, "pathlib.PurePosixPath"
    alias_scope \phase, pure_windows_path, pure_path, "pathlib.PureWindowsPath"
    alias_scope \phase, windows_path, path, "pathlib.WindowsPath"
    scope \phase, random, "random", "生成伪随机数, 打乱顺序或按指定规则随机抽样."
    scope \phase, random_class, "random.Random", "带独立内部状态的伪随机数生成器."
    scope \phase, re, "re", "提供按正则表达式搜索, 匹配, 拆分和替换文本的工具."
    scope \phase, re_match, "re.Match", "保存一次正则匹配位置及其中各捕获分组的内容."
    scope \phase, re_pattern, "re.Pattern", "保存已编译的正则模式, 可以多次使用."
    scope \phase, requests, "requests", "发送同步 HTTP 请求的第三方库, 常用于调用 API."
    scope \phase, requests_response, "requests.Response", "Requests 返回的响应, 包含状态码, 响应头和正文."
    scope \phase, requests_session, "requests.Session", "Requests 会话, 跨请求复用 Cookie, 连接和默认配置."
    scope \phase, requests_exceptions, "requests.exceptions", "包含超时, 连接错误和 HTTP 错误等异常."
    scope \phase, requests_models, "requests.models", "提供 HTTP 请求和响应对象相关类型."
    alias_scope \phase, requests_model_response, requests_response, "requests.models.Response"
    scope \phase, requests_sessions, "requests.sessions", "提供用于跨请求复用连接和设置的会话对象."
    alias_scope \phase, requests_sessions_session, requests_session, "requests.sessions.Session"
    scope \phase, statistics, "statistics", "计算平均值, 中位数, 方差和其他常用统计量."
    scope \phase, sys, "sys", "读取 Python 解释器信息, 参数, 模块以及标准输入输出流."
    scope \phase, time, "time", "读取时间戳和计时器, 转换时间格式或暂停程序."
.endm

.section .rdata,"dr"
.globl library_text_base
library_text_base:
    all_scopes 0
    all_scopes 1
.balign 4
.globl library_scopes
library_scopes:
    all_scopes 2
.globl library_scopes_end
library_scopes_end:
