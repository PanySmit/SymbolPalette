import Foundation

/// Built-in symbol table. Format: `char|中文名|english|aliases(comma separated)`
enum SymbolSeed {

    static func build() -> [Symbol] {
        var out: [Symbol] = []
        out += parse(math, .math)
        out += parse(arrow, .arrow)
        out += parse(greek, .greek)
        out += parse(punct, .punct)
        out += parse(currency, .currency)
        out += parse(unit, .unit)
        return out
    }

    private static func parse(_ raw: String, _ category: SymbolCategory) -> [Symbol] {
        raw.split(separator: "\n").enumerated().compactMap { index, line in
            let parts = line.split(separator: "|", omittingEmptySubsequences: false)
            guard parts.count >= 3 else { return nil }
            let char = parts[0].trimmingCharacters(in: .whitespaces)
            guard !char.isEmpty else { return nil }
            let zh = parts[1].trimmingCharacters(in: .whitespaces)
            let en = parts[2].trimmingCharacters(in: .whitespaces)
            let aliases: [String] = parts.count > 3
                ? parts[3].split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                : []
            return Symbol(
                id: "\(category.rawValue).\(index)",
                char: char,
                zh: zh,
                en: en,
                aliases: aliases,
                category: category
            )
        }
    }

    private static let math = """
≈|约等于|approx|ap,approxeq
≠|不等于|not equal|ne,neq
≤|小于等于|less or equal|le,leq
≥|大于等于|greater or equal|ge,geq
≪|远小于|much less|
≫|远大于|much greater|
±|正负|plus minus|pm
∓|负正|minus plus|
×|乘|multiply|times,mul
÷|除|divide|div
·|点乘|dot|middot
⋅|点积|dot product|
∙|圆点|bullet dot|
√|根号|square root|sqrt
∛|立方根|cube root|cbrt
∜|四次根|fourth root|
∞|无穷|infinity|inf
∑|求和|sum|
∏|连乘|product|
∫|积分|integral|int
∬|二重积分|double integral|
∮|环路积分|contour integral|
∂|偏导|partial|partial
∇|梯度|nabla|grad
∆|增量|increment|delta
∈|属于|element of|in
∉|不属于|not element of|notin
⊂|真子集|subset|
⊃|超集|superset|
⊆|子集|subset or equal|subseteq
⊇|超集|superset or equal|supseteq
∪|并集|union|cup
∩|交集|intersection|cap
∅|空集|empty set|empty
∀|任意|for all|forall
∃|存在|exists|
∄|不存在|not exists|
¬|非|not|neg
∧|且|and|wedge
∨|或|or|vee
⊕|异或|xor|oplus
⊗|张量积|tensor|
⊥|垂直|perpendicular|perp
∠|角|angle|
≅|全等|congruent|
∼|相似|similar|
∝|正比|proportional|prop
≡|恒等|identical|equiv
≢|不恒等|not identical|
∴|所以|therefore|
∵|因为|because|
⌈|上取整|ceiling left|ceil
⌉|上取整右|ceiling right|
⌊|下取整|floor left|floor
⌋|下取整右|floor right|
⟨|左尖括号|angle bracket left|
⟩|右尖括号|angle bracket right|
½|二分之一|one half|
⅓|三分之一|one third|
¼|四分之一|one quarter|
⅔|三分之二|two thirds|
¾|四分之三|three quarters|
⅛|八分之一|one eighth|
⅜|八分之三|three eighths|
⅝|八分之五|five eighths|
⅞|八分之七|seven eighths|
′|撇|prime|
″|双撇|double prime|
‰|千分号|per mille|
‱|万分号|per ten thousand|
№|编号|numero|
"""

    private static let arrow = """
→|右箭头|right arrow|rightarrow,to
←|左箭头|left arrow|leftarrow,from
↑|上箭头|up arrow|uparrow
↓|下箭头|down arrow|downarrow
↔|双向箭头|left right arrow|leftrightarrow
↕|上下箭头|up down arrow|
⇒|推出|right double arrow|implies
⇐|左双箭头|left double arrow|
⇑|上双箭头|up double arrow|
⇓|下双箭头|down double arrow|
⇔|等价|left right double arrow|iff
⇕|上下双箭头|up down double arrow|
↦|映射|maps to|mapsto
⟶|长右箭头|long right arrow|
⟵|长左箭头|long left arrow|
⟷|长双向箭头|long left right arrow|
⇄|左右箭头|right left arrow|
⇆|左右箭头|left right arrow|
↺|逆时针|anticlockwise|
↻|顺时针|clockwise|
⟳|顺时针实心|clockwise filled|
⟲|逆时针实心|anticlockwise filled|
↗|右上箭头|up right arrow|northeast
↘|右下箭头|down right arrow|southeast
↖|左上箭头|up left arrow|northwest
↙|左下箭头|down left arrow|southwest
⤴|上折箭头|arrow up then right|
⤵|下折箭头|arrow down then right|
↪|右钩箭头|right hook arrow|
↩|左钩箭头|left hook arrow|
⇢|右虚线箭头|right dashed arrow|
⇠|左虚线箭头|left dashed arrow|
⇡|上虚线箭头|up dashed arrow|
⇣|下虚线箭头|down dashed arrow|
⇉|双右箭头|right paired arrows|
⇇|双左箭头|left paired arrows|
⇈|双上箭头|up paired arrows|
⇊|双下箭头|down paired arrows|
⟹|长推出|long right double arrow|
⟸|长左双箭头|long left double arrow|
⟺|长等价|long left right double arrow|
"""

    private static let greek = """
α|阿尔法|alpha|
β|贝塔|beta|
γ|伽马|gamma|
δ|德尔塔|delta|
ε|艾普西龙|epsilon|
ζ|泽塔|zeta|
η|伊塔|eta|
θ|西塔|theta|
ι|约塔|iota|
κ|卡帕|kappa|
λ|兰姆达|lambda|
μ|缪|mu|
ν|纽|nu|
ξ|克西|xi|
ο|奥密克戎|omicron|
π|派|pi|
ρ|柔|rho|
σ|西格玛|sigma|
ς|终西格玛|final sigma|
τ|陶|tau|
υ|宇普西龙|upsilon|
φ|斐|phi|
χ|卡伊|chi|
ψ|普西|psi|
ω|欧米伽|omega|
Α|阿尔法大写|Alpha|
Β|贝塔大写|Beta|
Γ|伽马大写|Gamma|
Δ|德尔塔大写|Delta|
Ε|艾普西龙大写|Epsilon|
Ζ|泽塔大写|Zeta|
Η|伊塔大写|Eta|
Θ|西塔大写|Theta|
Ι|约塔大写|Iota|
Κ|卡帕大写|Kappa|
Λ|兰姆达大写|Lambda|
Μ|缪大写|Mu|
Ν|纽大写|Nu|
Ξ|克西大写|Xi|
Ο|奥密克戎大写|Omicron|
Π|派大写|Pi|
Ρ|柔大写|Rho|
Σ|西格玛大写|Sigma|
Τ|陶大写|Tau|
Υ|宇普西龙大写|Upsilon|
Φ|斐大写|Phi|
Χ|卡伊大写|Chi|
Ψ|普西大写|Psi|
Ω|欧米伽大写|Omega|
"""

    private static let punct = """
「|左直角引号|left corner bracket|
」|右直角引号|right corner bracket|
『|左双直角引号|left white corner bracket|
』|右双直角引号|right white corner bracket|
《|左书名号|left double angle bracket|
》|右书名号|right double angle bracket|
〈|左单书名号|left angle bracket|
〉|右单书名号|right angle bracket|
【|左方头括号|left black lenticular bracket|
】|右方头括号|right black lenticular bracket|
〔|左六角括号|left tortoise shell bracket|
〕|右六角括号|right tortoise shell bracket|
（|全角左圆括号|fullwidth left paren|
）|全角右圆括号|fullwidth right paren|
［|全角左方括号|fullwidth left bracket|
］|全角右方括号|fullwidth right bracket|
｛|全角左花括号|fullwidth left brace|
｝|全角右花括号|fullwidth right brace|
“|左双引号|left double quote|
”|右双引号|right double quote|
‘|左单引号|left single quote|
’|右单引号|right single quote|
、|顿号|ideographic comma|
。|句号|ideographic full stop|
，|全角逗号|fullwidth comma|
；|全角分号|fullwidth semicolon|
：|全角冒号|fullwidth colon|
？|全角问号|fullwidth question|
！|全角叹号|fullwidth exclamation|
…|省略号|ellipsis|
—|破折号|em dash|
～|波浪号|wave dash|
・|间隔号|katakana middle dot|
｜|全角竖线|fullwidth vertical bar|
／|全角斜杠|fullwidth slash|
＼|全角反斜杠|fullwidth backslash|
＠|全角at|fullwidth at|
＃|全角井号|fullwidth hash|
＄|全角美元|fullwidth dollar|
％|全角百分号|fullwidth percent|
＆|全角and|fullwidth ampersand|
＊|全角星号|fullwidth asterisk|
＋|全角加号|fullwidth plus|
－|全角减号|fullwidth minus|
＝|全角等号|fullwidth equals|
＜|全角小于|fullwidth less|
＞|全角大于|fullwidth greater|
　|全角空格|ideographic space|
〇|汉字零|ideographic zero|
§|章节号|section|
¶|段落号|pilcrow|
†|剑号|dagger|
‡|双剑号|double dagger|
•|项目符号|bullet|
※|参考标记|reference mark|
"""

    private static let currency = """
¥|人民币|yuan|rmb,cny
￥|人民币全角|fullwidth yen|
€|欧元|euro|eur
£|英镑|pound|gbp
₩|韩元|won|krw
₹|印度卢比|rupee|inr
₽|俄罗斯卢布|ruble|rub
₺|土耳其里拉|lira|try
₴|乌克兰格里夫纳|hryvnia|uah
₪|以色列谢克尔|shekel|ils
₫|越南盾|dong|vnd
₱|菲律宾比索|peso|php
₦|尼日利亚奈拉|naira|ngn
₡|哥斯达黎加科朗|colon|crc
₲|巴拉圭瓜拉尼|guarani|pyg
₵|加纳塞地|cedi|ghs
₸|哈萨克斯坦坚戈|tenge|kzt
₮|蒙古图格里克|tugrik|mnt
₼|阿塞拜疆马纳特|manat|azn
₾|格鲁吉亚拉里|lari|gel
฿|泰铢|baht|thb
₿|比特币|bitcoin|btc
¤|通用货币符号|currency sign|
¢|美分|cent|
$|美元|dollar|usd
₣|法郎|franc|
₤|里拉|lire|
₧|比塞塔|peseta|
৲|孟加拉卢比|bengali rupee|
₠|欧元旧符号|euro currency|
"""

    private static let unit = """
℃|摄氏度|celsius|
℉|华氏度|fahrenheit|
°|度|degree|
µ|微|micro|
Å|埃|angstrom|
㎜|毫米|millimeter|mm
㎝|厘米|centimeter|cm
㎞|千米|kilometer|km
㎎|毫克|milligram|mg
㎏|千克|kilogram|kg
㎕|微升|microliter|
㎖|毫升|milliliter|ml
ℓ|升|liter|l
㎥|立方米|cubic meter|
㎡|平方米|square meter|
㎐|赫兹|hertz|hz
㎑|千赫|kilohertz|khz
㎒|兆赫|megahertz|mhz
㎓|吉赫|gigahertz|ghz
㎳|毫秒|millisecond|ms
㎲|微秒|microsecond|
㎁|纳安|nanoampere|
㎂|微安|microampere|
㎃|毫安|milliampere|
㎺|皮瓦|picowatt|
㎽|毫瓦|milliwatt|
㎿|兆瓦|megawatt|
㎧|米每秒|meter per second|
㎨|米每二次方秒|meter per second squared|
"""
}
