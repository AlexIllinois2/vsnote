// 单一来源的 Release Note（v1.2.0），被 release.js 与 gen-update-json.cjs 共用，
// 确保 Gitee Release body 与 update-windows-x86_64.json 的 notes 完全一致。
const VERSION = '1.2.0';

const notesLines = [
  '## ⬇️ 下载',
  '',
  '> **🏆 推荐大多数用户选择：** [⬇ TizuMark_' + VERSION + '_x64-setup.exe](https://gitee.com/tizu/tizu-mark/releases/download/v' + VERSION + '/TizuMark_' + VERSION + '_x64-setup.exe)',
  '>',
  '> **🛠 企业/批量部署：** [⬇ TizuMark_' + VERSION + '_x64_en-US.msi](https://gitee.com/tizu/tizu-mark/releases/download/v' + VERSION + '/TizuMark_' + VERSION + '_x64_en-US.msi)',
  '>',
  '> **📦 绿色版（免安装）：** [⬇ TizuMark_' + VERSION + '_x64.exe](https://gitee.com/tizu/tizu-mark/releases/download/v' + VERSION + '/TizuMark_' + VERSION + '_x64.exe)',
  '',
  '### 三种安装包说明',
  '',
  '| 安装包 | 适用人群 | 特点 |',
  '|--------|---------|------|',
  '| ⭐ **NSIS 安装包 (.exe)** — **推荐** | 绝大多数 Windows 用户 | 传统的 setup 向导安装，支持自定义安装路径、创建桌面快捷方式、自动注册文件关联。双击即装，即装即用。 |',
  '| **MSI 安装包 (.msi)** | 企业 IT 管理员、需要批量部署的用户 | 标准的 Windows Installer 格式，支持组策略推送、静默安装（msiexec /i TizuMark_' + VERSION + '_x64_en-US.msi /qn）、适合企业环境集中管理。 |',
  '| **绿色版 (.exe)** | 追求便携的用户 | 单文件免安装，解压即用，适合 U 盘携带、临时使用，不写注册表。 |',
  '',
  '---',
  '',
  '## ✨ v' + VERSION + ' 更新内容',
  '',
  '### 新增',
  '- Linux 发布产物附带 nix 一键安装脚本（vsnote_<版本>_nix_amd64.sh），与 deb 放同一目录即可一键安装',
  '- 文件菜单整理：打开/导出 SQLite db 归入「打开」分组，快捷键设置与设置相邻',
  '',
  '### 改进',
  '- 整行粘贴对齐 VS Code：粘贴以换行结尾的整行内容时，整行插入到当前行上方，不再破坏当前行结构',
  '',
  '### 修复',
  '- 修复 Shift+方向键连续扩选时选中高亮未重锚选区，导致选区断开、起始点漂移',
  '',
  '> 使用中遇到问题欢迎加 QQ 群：1035294939',
];

module.exports = { VERSION, notesLines };
