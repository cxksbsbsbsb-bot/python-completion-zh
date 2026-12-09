"use strict";

const { hasBuiltinSymbol, translateSymbol } = require("./builtin-symbols");

// 同名的自定义方法可以有不同的行为. 用原文识别对应的内置方法.
const builtinDocs = new Map([
    ["startswith", [/starts with (?:the specified )?(?:prefix|specified prefix)/i,
        "检查字符串是否以 `prefix` 开头. 匹配返回 `True`, 否则返回 `False`.\n\n`prefix` 可以是一段文字, 也可以是由多个前缀组成的元组. `start` 和 `end` 可限定检查范围, `end` 对应的位置不包含在范围内."]],
    ["endswith", [/ends with (?:the specified )?(?:suffix|specified suffix)/i,
        "检查字符串是否以 `suffix` 结尾. 匹配返回 `True`, 否则返回 `False`.\n\n`suffix` 可以是一段文字或一个元组. `start` 和 `end` 可限定检查范围."]],
    ["strip", [/(?:leading and trailing whitespace|leading and trailing characters removed)/i,
        "返回去掉首尾空白后的新字符串.\n\n如果传入 `chars`, 就从首尾去掉其中列出的字符. 例如 `\" 5100\\n\".strip()` 得到 `\"5100\"`."]],
    ["lstrip", [/(?:with leading whitespace removed|with leading characters removed)/i,
        "返回去掉开头空白后的新字符串. 如果传入 `chars`, 就从开头去掉其中列出的字符."]],
    ["rstrip", [/(?:with trailing whitespace removed|with trailing characters removed)/i,
        "返回去掉末尾空白后的新字符串. 如果传入 `chars`, 就从末尾去掉其中列出的字符."]],
    ["split", [/(?:list of the (?:substrings|words)|using sep as the (?:separator|delimiter))/i,
        "把字符串拆成一个列表. `sep` 指定分隔符. 默认按空白拆分.\n\n`maxsplit` 指定最多拆几次, 默认 `-1` 表示不限次数. 例如 `\"模型A,120\".split(\",\")` 得到 `[\"模型A\", \"120\"]`."]],
    ["rsplit", [/(?:list of the (?:substrings|words)|using sep as the (?:separator|delimiter))/i,
        "把字符串拆成一个列表. 指定 `maxsplit` 后, 从右边开始计算拆分次数. `sep` 指定分隔符, 默认按空白拆分."]],
    ["splitlines", [/(?:list of the lines|breaking at line boundaries)/i,
        "按换行位置拆分字符串, 返回每一行组成的列表. `keepends=True` 时保留每行的换行符."]],
    ["join", [/(?:separator between elements|concatenation of the strings|result of concatenating)/i,
        "把多段文字拼成一个字符串, 并在相邻两项之间插入当前字符串作为分隔符. 例如 `\",\".join([\"A\", \"B\"])` 得到 `\"A,B\"`."]],
    ["replace", [/(?:occurrences of substring|replacing all occurrences)/i,
        "返回替换后的新字符串. `old` 是要找的内容, `new` 是替换成的内容. `count` 可限制替换次数."]],
    ["find", [/(?:lowest index in S|lowest index of the substring)/i,
        "查找子字符串第一次出现的位置. 找到时返回从 `0` 开始的索引, 找不到时返回 `-1`. `start` 和 `end` 可限定查找范围."]],
    ["lower", [/(?:converted to lowercase|converted to lower case)/i,
        "返回转换为小写的新字符串."]],
    ["upper", [/(?:converted to uppercase|converted to upper case)/i,
        "返回转换为大写的新字符串."]],
    ["swapcase", [/(?:uppercase characters converted|lowercase characters converted|swapped case)/i,
        "返回交换大小写后的新字符串. 大写改成小写, 小写改成大写."]],
    ["isdigit", [/(?:all characters in the string are digits|all characters are digits)/i,
        "如果字符串非空并且每个字符都是数字字符, 返回 `True`, 否则返回 `False`."]],
    ["append", [/(?:append (?:object|item) to the end of the list)/i,
        "把一个元素加到列表末尾. 这个操作会修改原列表, 返回 `None`."]],
    ["extend", [/(?:extend list by appending|extend the list)/i,
        "依次把可迭代对象中的元素加到列表末尾. 这个操作会修改原列表, 返回 `None`."]],
    ["get", [/return the value for key if key is in the dictionary/i,
        "按键从字典取值. 键不存在时返回 `default`, 默认值为 `None`."]],
    ["items", [/(?:view on the dictionary's items|view object.*items)/i,
        "返回一个可以遍历字典键值对的视图. 使用 `for` 循环时, 每次可以取出一个键和它对应的值."]],
    ["keys", [/(?:view on the dictionary's keys|view object.*keys)/i,
        "返回一个可以遍历字典所有键的视图."]],
    ["values", [/(?:view on the dictionary's values|view object.*values)/i,
        "返回一个可以遍历字典所有值的视图."]],
    ["open", [/(?:open file and return a stream|open a file, returning)/i,
        "打开文件并返回文件对象. `mode` 控制读写方式, `encoding` 指定文本编码. 常用模式有 `r` (读取), `w` (覆盖写入) 和 `a` (追加写入)."]],
    ["len", [/(?:return the number of items in a container)/i,
        "返回对象中元素的个数. 例如 `len([10, 20])` 得到 `2`."]],
    ["input", [/(?:read a string from standard input)/i,
        "读取用户输入的一行, 返回字符串. 可以传入 `prompt` 来显示输入提示."]],
    ["print", [/(?:prints the values to a stream)/i,
        "把值显示出来. `sep` 控制多个值之间的分隔符, `end` 控制最后追加什么, 默认是换行."]],
]);

function translateBuiltin(name, text) {
    const entry = builtinDocs.get(name);
    const prose = text.replace(/&nbsp;/g, " ").replace(/\s+/g, " ");
    return entry?.[0].test(prose) ? entry[1] : translateSymbol(name, prose);
}

function hasBuiltinDocumentation(name) {
    return builtinDocs.has(name) || hasBuiltinSymbol(name);
}

module.exports = { hasBuiltinDocumentation, translateBuiltin };
