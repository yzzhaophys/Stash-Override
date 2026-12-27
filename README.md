# Stash 复写

在 iPhone 上用 Safari 点「一键安装」。如未唤起 Stash，长按「复制地址」复制链接，在 Stash 中添加远程复写。已用相同远程地址安装的复写只需更新。

合集与单份二选一。合集包括 24 份复写，启用后涉及 79 个 HTTPS 解密主机，覆盖同主机的其他请求。只需部分应用时优先选单份。原有应用参数独立命名，切换到合集后请重新检查参数。合集尚未经过全量实机验证。

| 复写 | Stash | 远程地址 |
|---|---|---|
| [去广告合集](Collection/AdBlock.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Collection/AdBlock.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Collection/AdBlock.stoverride) |

## System 系统复写

| 复写 | Stash | 远程地址 |
|---|---|---|
| [General · DNS 与通用拦截](System/General.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/System/General.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/System/General.stoverride) |

General 2.0.1 保留 error 日志等级和腾讯、阿里 DoH。请放在应用复写下方。主配置需提供 R-httpdns-cn，并以 REJECT 引用 R-ipv6-all。PCDN 和通用拒绝列表由主配置管理。

升级前请停用旧 IPv6-Fallback。General 的「拦截 IPv6」默认开启，会将 R-ipv6-all 替换为 ::/0。需要沿用原放行效果时请选择关闭，使用 2001:db8::1/128 占位，其他 IPv6 按既有规则分流。此选项不更改 DNS 解析或节点设置。

General 和 ByteDance 的 HTTPDNS 策略分别选择 REJECT（默认）或 REJECT-DROP，均不提前匹配。若规则重叠，以先命中的规则为准。两个 UDP 443 开关都对所有应用生效，要解除这两处限制需同时关闭。主配置仍可能拦截。

## 单独安装

| 复写 | Stash | 远程地址 |
|---|---|---|
| [高德地图](Override/Amap.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Amap.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Amap.stoverride) |
| [银行开屏测试版](Override/Bank.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Bank.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Bank.stoverride) |
| [哔哩哔哩](Override/Bilibili.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Bilibili.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Bilibili.stoverride) |
| [中国移动](Override/ChinaMobile.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/ChinaMobile.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/ChinaMobile.stoverride) |
| [中国联通](Override/ChinaUnicom.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/ChinaUnicom.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/ChinaUnicom.stoverride) |
| [小宇宙](Override/CosmosFM.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/CosmosFM.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/CosmosFM.stoverride) |
| [携程旅行](Override/Ctrip.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Ctrip.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Ctrip.stoverride) |
| [大麦](Override/Damai.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Damai.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Damai.stoverride) |
| [滴滴出行](Override/DiDi.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/DiDi.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/DiDi.stoverride) |
| [ByteDance · 抖音、番茄小说和红果短剧](Override/ByteDance.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/ByteDance.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/ByteDance.stoverride) |
| [粉笔](Override/Fenbi.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Fenbi.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Fenbi.stoverride) |
| [闲鱼](Override/Goofish.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Goofish.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Goofish.stoverride) |
| [京东](Override/JD.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/JD.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/JD.stoverride) |
| [美柚](Override/MeetYou.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/MeetYou.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/MeetYou.stoverride) |
| [美团](Override/Meituan.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Meituan.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Meituan.stoverride) |
| [网易云音乐](Override/NetEaseMusic.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/NetEaseMusic.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/NetEaseMusic.stoverride) |
| [拼多多](Override/Pinduoduo.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Pinduoduo.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Pinduoduo.stoverride) |
| [QQ音乐](Override/QQMusic.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/QQMusic.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/QQMusic.stoverride) |
| [铁路12306](Override/Railway12306.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Railway12306.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Railway12306.stoverride) |
| [小红书](Override/RedNote.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/RedNote.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/RedNote.stoverride) |
| [淘宝](Override/Taobao.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Taobao.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Taobao.stoverride) |
| [航旅纵横](Override/Umetrip.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Umetrip.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Umetrip.stoverride) |
| [微博](Override/Weibo.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Weibo.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Weibo.stoverride) |
| [知乎](Override/Zhihu.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Zhihu.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Override/Zhihu.stoverride) |

## 开屏过滤

**第一批 2.0.0** 新增 17 个解密主机，含京东三个共享 API。关闭改写开关不会取消解密。更新前请阅读[解密范围、开关及回退说明](CHANGELOG.md)。使用京东私有 TLS 拦截前请确认已在本机启用并信任自己的 MitM 证书。

此前版本启用的素材与 API 主机仍然保留。拼多多使用 api.pinduoduo.com、api.yangkeduo.com，中国移动使用 client.app.coc.10086.cn，京东使用 storage.360buyimg.com。解密范围包括这些主机的其他 HTTPS 请求。拼多多只模拟 cappuccino/splash，新增的移动接口只匹配 getAdverList。京东按目录与尺寸识别图片，按 material-video/video/ 目录拒绝视频，共用该目录的正常素材也可能受影响。

## 应用专项网络开关

京东专属 HTTPDNS 默认提前执行 REJECT-NO-DROP，美团和小红书默认使用普通 REJECT，可选 REJECT-DROP 或「跟随通用配置」。跟随时仅跳过本组。若希望专项策略优先，请确认生效规则中应用位于 General 之前。

高德、哔哩哔哩、京东、小红书、微博和美团的专属 QUIC 默认开启。美团匹配 mquic-*.meituan.com 的全部连接，其他五款按域名限定协议或 UDP 443。关闭专项仍受 General 和 ByteDance 全局 UDP 443 规则影响。

## ByteDance 2.0.0

ByteDance 2.0.0 合并了 [nethao 的 38 条上游规则](https://github.com/nethao/openwrt-shortdrama-adblock/blob/6323c40c88f8e8da84245f3ddd96fdf64e6595b8/rules/shortdrama-adblock.yaml) 和原版专项规则，保留 3 个 MitM 主机及抖音路径过滤。另保留 dig.zjurl.cn。单份和 AdBlock 二选一。

新增开关默认开启。特殊端口会拦截所有应用的 TCP 和 UDP 8658、8900、9681。专属 HTTPDNS 组含 TNC、三个 IPv4 网段或地址、一个 IPv6 网段，可能覆盖其他业务。放行全局 IPv6 后该组仍有效。抖音翻页异常时可单独关闭「推广与第三方资源」排查 klink。关闭上游核心正则不会停用原有专项规则。

原抖音、番茄小说和红果短剧合并为 ByteDance。使用单份时，请先停用 Douyin 和 FanqieNovel，再安装 ByteDance 并检查参数。旧地址保留原版，不会自动迁移。使用 AdBlock 合集时只需更新合集。

## 开屏广告维护原则

**去除开屏广告是应用复写的核心目标。** 用户应能直接进入可用首页，无广告闪现、白屏、空等倒计时或额外启动延迟。先保证正常启动和敏感信息安全，再处理弹窗、信息流、横幅等次要广告。

1. **先查开屏。** 对照上游、上一可用版本和漏拦反馈，依次检查启动配置、广告选取、图片与视频预加载、缓存和展示。保留已验证的私人增量，避免为精简规则丢失开屏能力。
2. **按请求选择处理方式。** 优先核对 MitM 主机、Mock 路径和返回结构。独立广告域名可精准拒绝，综合启动接口只清理已确认的广告字段。避免整站封锁、清空初始化响应或扩大到敏感接口。检查提前拒绝是否绕过 HTTP 引擎。
3. **按应用独立验收。** 秋风仅作兜底，日常维护保持其配置不变。分别核对单份与合集，记录多次冷启动、再次打开和后台返回时的广告展示、首页可用时间和业务异常。区分专项规则与兜底命中，离线通过或一次未出现广告均不能标为实机验证通过。
4. **记录缺口与回退。** 发布说明列出开屏覆盖变化、新增解密主机、未验证场景和回退版本。出现开屏回退、启动变慢或业务误伤时优先修复，必要时回退相关改动。

## 应用去广告复写更新规范

应用复写已采用的专项规则按上游当前版本确定默认状态。上游有开关时沿用其默认值，直接生效的规则默认开启，注释掉或默认停用的规则保持停用。上游更新时逐项核对，记录来源版本及默认值变化。每类保留独立关闭选项，明确标注域名、端口或地址范围及跨应用影响。新增规则先核对上游用途、共享地址和正常业务回退，记录实测情况。单份和合集使用相同默认值。沿用原参数键和选项值，尊重用户已有选择。

主配置管理分流、出口、PCDN 与通用拒绝。General 管理通用 HTTPDNS、IPv6、STUN 和 UDP 443。应用复写可保留经审查的上游专属 HTTPDNS、QUIC、端口和 IP 拒绝规则，须提供独立控制，说明跨应用影响。禁止引入业务直连或指定代理。

应用专属 HTTPDNS 的启停沿用上游。私人版当前保留普通 REJECT 和 REJECT-DROP 策略选项。关闭专项过滤后继续按其他规则匹配。

1. **同步上游**。保留快照及许可，检查通用策略和专项拦截的重叠，保留已验证的私人增量，检查正常业务和误伤。
2. **检查开关**。关闭过滤后，该组规则不再匹配，让请求继续按主配置处理。不得用 DIRECT、代理组或脚本代替关闭。主配置仍可能拒绝该请求。
3. **验证更新**。检查上下游规则冲突、共享域名、解密范围及每个参数的可选值。分别测试广告命中、正常业务和关闭后的回退。记录未实测项。旧订阅兼容文件不进入合集。
4. **同步发布**。运行 `ruby build.rb` 检查在用单份并重新生成合集，核对差异后同步发布。记录版本、覆盖变化、误伤风险和参数迁移提示。

## 维护

编辑 Override 下的独立文件后运行 ruby build.rb 生成合集，或推送到 main 后由 Actions 自动构建。构建不直接拉取上游。合并上游前检查敏感接口、解密清单和脚本。发布前在设备上验证正常业务。

上游为 [your98k/Rule-Hub](https://github.com/your98k/Rule-Hub/tree/435228b690eaa918e8175cbe15e5d9a6537a73ba)，私人维护者 yzzhao。ByteDance 图标来自 [LobeHub](https://github.com/lobehub/lobe-icons)，其他图标来自 [luestr/IconResource](https://github.com/luestr/IconResource)。保留各文件来源信息，仅供学习研究与个人自用，请勿商用。

上游快照及 MIT 许可见 [upstream/nethao](upstream/nethao)。更新时核对 network_rules.rb 的分组和选项，运行 ruby build.rb 验证单份与合集。
