/// Product brand (fork of Venera → light novel desktop).
const appBrandName = 'Novvera';

/// Official repository.
const appRepoUrl = 'https://github.com/YeXuanHs/novvera-app';

const appRepoReleasesUrl = '$appRepoUrl/releases';

/// Update check / download hit GitHub directly (no traffic proxy).
const appVersionJsonUrl =
    'https://raw.githubusercontent.com/YeXuanHs/novvera-app/main/publish/version.json';
const appReleasesApiUrl =
    'https://api.github.com/repos/YeXuanHs/novvera-app/releases/latest';
const appRepoPubspecUrl =
    'https://raw.githubusercontent.com/YeXuanHs/novvera-app/main/pubspec.yaml';

/// Community QQ group invite.
const appQqGroupUrl = 'https://qm.qq.com/q/P2br4CwKsy';

/// If window width is less than this value, it is considered as mobile.
const changePoint = 600;

/// If window width is less than this value, it is considered as tablet.
///
/// If it is more than this value, it is considered as desktop.
const changePoint2 = 1300;

/// Desktop Chrome 124 UA for novel HTML + CF Verify WebView.
///
/// Used by huanmeng, linovelib, and wenku8 **website** HTML. Keep Dio and the
/// challenge WebView on the same string so `cf_clearance` matches.
/// Never use Mobile Chrome here. wenku8 App relay keeps Dalvik separately.
const webUA =
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36";

/// Pages for all books is started from this value.
const firstPage = 1;

/// Chapters for all books is started from this value.
const firstChapter = 1;

/// 关于页的致谢/开发人员条目（头像全部打包进 assets/credits）。
class AboutPerson {
  final String name;
  final String role;
  final String description;
  final String avatar;
  final String? url;

  const AboutPerson({
    required this.name,
    required this.role,
    required this.description,
    required this.avatar,
    this.url,
  });
}

/// 开发人员清单（Sora 排第一）。
const List<AboutPerson> aboutDevelopers = [
  AboutPerson(
    name: 'Sora',
    role: '开发人员',
    description: '文库V2加密算法逆向 · 哔哩绕盾挖源 · relay 编写 · 网页解析逻辑 · 项目提出者 · 云更版维护人员',
    avatar: 'assets/credits/avatar_sora.jpg',
    url: 'https://github.com/YeXuanHs',
  ),
  AboutPerson(
    name: '马的服了',
    role: '开发人员',
    description: '哔哩图像验证算法 · 文库绕盾挖源 · 软件加载优化 · 本地版维护人员',
    avatar: 'assets/credits/avatar_mahanshou.jpg',
    url: 'https://github.com/aceacd12',
  ),
];

/// 致谢：参考/借鉴过的开源项目。
const List<AboutPerson> aboutCredits = [
  AboutPerson(
    name: 'MewX',
    role: 'MewX/light-novel-library_Wenku8_Android',
    description:
        '轻小说文库第三方 Android 应用。虽然仓库把核心逻辑抽成了 stub，但从 Release 逆向出来的接口和加密算法对本软件帮助巨大。',
    avatar: 'assets/credits/avatar_mewx.png',
    url: 'https://github.com/MewX/light-novel-library_Wenku8_Android',
  ),
  AboutPerson(
    name: 'venera',
    role: 'venera-app/venera',
    description: '本软件的界面外壳基于 venera 修改而来，内部逻辑已彻底重写（只沿用了外观壳子）。',
    avatar: 'assets/credits/avatar_venera.png',
    url: 'https://github.com/venera-app/venera',
  ),
];
