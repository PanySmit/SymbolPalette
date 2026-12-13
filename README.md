# 符号面板 · SymbolPalette

一个常驻 macOS 后台的特殊符号快速输入面板。双击右侧 `⌥`（Option）唤起，搜索或点选后把符号插入当前光标处——不用再打开「表情与符号」面板翻菜单。

支持中文、英文、拼音首字母搜索，中文输入法激活时也能正常插入。

![截图](docs/screenshot.png)

## 特性

- **274 个内置符号**，分六类：数学 / 箭头 / 希腊 / 标点 / 货币 / 单位
- **双击右侧 `⌥` 唤起**（或长按 0.45 秒），不打扰当前工作流
- **不抢焦点**：面板浮现时原 App 仍是活动窗口，插入目标不会丢
- **中文输入法可用**：搜索框是真正的文本输入框，拼音组词正常
- **三级注入策略**：无障碍写入 → 剪贴板粘贴（自动切 ASCII 输入源）→ Unicode 事件
- **可拖动**：按住面板任意位置拖动，位置会被记住
- **点击面板外自动关闭**，右键面板可退出
- 使用频率参与排序，常用符号自动靠前
- 纯本地运行，不联网、不收集任何数据

## 系统要求

- macOS 14 (Sonoma) 或更高
- Apple Silicon / Intel 均可（仓库内提供 arm64 构建）

## 安装

### 方式一：下载 DMG（推荐）

1. 下载 `SymbolPalette-0.1.0.dmg`
2. 双击打开，把 `SymbolPalette` 拖进 `Applications` 文件夹
3. 首次打开如果被 Gatekeeper 拦截：右键点击 App →「打开」，或执行：

   ```bash
   xattr -dr com.apple.quarantine /Applications/SymbolPalette.app
   ```

4. 打开后按下方「首次授权」操作

> 预编译版本使用 ad-hoc 签名，未做 Apple 公证，因此需要上述一步。

### 方式二：下载 ZIP

解压 `SymbolPalette-0.1.0.zip` 得到 `SymbolPalette.app`，同样拖进 `Applications`。

### 方式三：从源码构建

只需要 Command Line Tools，不需要完整的 Xcode：

```bash
git clone https://github.com/PanySmit/SymbolPalette.git
cd SymbolPalette
./build.sh release install   # 构建并安装到 /Applications
```

## 首次授权

App 需要「辅助功能」权限来监听双击手势和注入文本：

1. 启动 App 后会弹出提示，进入 **系统设置 → 隐私与安全性 → 辅助功能**
2. 勾选 `SymbolPalette`（没有的话点 `+` 添加 `/Applications/SymbolPalette.app`）
3. 授权后无需重启，约 2 秒内自动生效

## 使用

1. 把光标放到任意输入框
2. **双击右侧 `⌥`** 唤起面板
3. 输入中文 / 英文 / 拼音搜索，`↑↓←→` 选择
4. `⏎` 或点击插入，`esc` 或点击面板外关闭
5. `⇥` 切换分类，`Shift+⇥` 反向切换

退出：在面板上右键 →「退出 SymbolPalette」。程序没有 Dock 图标和菜单栏图标。

## 工作原理

```
CGEventTap (主线程)
  └─ ModifierGesture        双击 / 长按判定
       └─ PaletteController 显示 NSPanel（nonactivating）
            ├─ NSTextField   中文输入法组词
            └─ 选中符号
                 └─ InsertionEngine
                      ├─ AXSelectedText     无障碍直接写入
                      ├─ 剪贴板 + ⌘V         切 ASCII 输入源后粘贴
                      └─ CGEvent Unicode     兜底
```

几个实现上的关键点：

- 面板是 `NSPanel(.nonactivatingPanel)`，显示时 `makeKey()` 让输入框拿到键盘，但不激活 App
- 注入失败会回退到下一级策略，避免「点了没反应」
- 粘贴前临时切换到 ASCII 输入源，绕开中文输入法对按键流的拦截，完成后再切回

## 已知限制

- **安全输入**：密码框等开启 Secure Input 的场景，系统不把按键交给事件监听，面板不会响应
- **个别 Electron 应用**可能声称支持无障碍写入但实际不生效，此时可改为粘贴策略
- 未签名 / 未公证，仅适合自用或小范围分发
- 修改源码重新构建后，需要重新授予辅助功能权限（ad-hoc 签名的固有限制）

## 隐私

- 不发起任何网络请求
- 符号使用频率仅保存在本机 `UserDefaults`
- 剪贴板内容在粘贴后会恢复原值

## License

[MIT](LICENSE)
