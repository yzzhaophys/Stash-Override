# 更新记录

## 2026-12-30 · 大麦 2.3.1

在保留全局 IPv6 放行的设备上逐个进行冷启动对照。仅拦截无域名 `2408:4001:f10::329/128` 的 TCP 443 时，两轮均未出现开屏广告，实际命中 TLS 连接。最后一轮首页和购票入口正常，验证到选票或确认订单环节，未提交或付款。

单份和合集同步加入这条规则。TCP 80、UDP、其他地址及带域名连接不受该条规则影响。无域名时无法按应用识别流量，其他应用访问同一 IP 和端口时也可能命中。现有 AMDC 及 HTTP 改写保持原样，未新增 MitM 主机。若使用其他网络或观察到相关业务异常，可停用大麦复写或回退到 2.3.0。

## 2026-12-30 · fmz200 对照补漏

对照奶思维护的 [fmz200 Stash 快照 d9154b4](https://github.com/fmz200/wool_scripts/tree/d9154b4564681bb5de175adf5b9b87dcb18362fe/Stash)，采用四条精确广告域名和一条广告接口：

- 高德 2.2.1 增加 `optimus-ads.amap.com.w.alikunlun.com`，补原广告主机之外的 CDN 别名。
- 美团 2.1.1 增加 `mads.meituan.com` 与 `ad.e.waimai.sankuai.com`，限定到这两个广告主机。
- 微博 2.1.1 增加 `adimg.vue.weibo.com`，补已有 `adimg.uve.weibo.com` 之外的广告图片主机。
- 知乎 2.0.1 在已配置的 `www.zhihu.com` 上对 `/commercial_api/banners_v3/mobile_banner` 返回空响应。相邻路径和其他主机通过排除测试。

单份与 AdBlock 同步。解密主机、脚本及参数范围未变。ByteDance 继续使用独立专项基线，中国联通保持下架。静态测试通过，尚无设备端效果记录。[fmz200 许可](upstream/fmz200/LICENSE)。

## 2026-12-30 · 下架中国联通复写

移除中国联通 1.1.0 单份和安装入口，AdBlock 合集从 23 份减为 22 份。移除的两条联通广告域名仍在 [秋风规则](https://github.com/TG-Twilight/AWAvenue-Ads-Rule/blob/0e8b7f9f48530eebd0f7e5883a76475deb468310/Filters/AWAvenue-Ads-Rule-Clash.yaml) 中。设备实际命中取决于当前规则配置。合集用户可更新原地址，单份用户需在 Stash 停用并移除旧复写。需要回退时可下载 [1.1.0 历史文件](https://github.com/yzzhaophys/Stash-Override/blob/04b0d6e8c730c49bd40680c40fb8fb7efa705b80/Override/ChinaUnicom.stoverride)。其他单份规则和系统复写维持原版本。已通过合集构建和静态测试。

## 2026-12-30 · 大麦 2.3.0、高德 2.2.0

大麦对照 [Rule-Hub DaMai 2.0.0](https://github.com/your98k/Rule-Hub/blob/614af83e96a90a0cc722880ef4d6272475b42e64/Stash/DaMai.stoverride)，在既有「我的页推广」开关下增加会员推广列表与底部推广卡片清理。开屏响应和 2.2.0 精确 AMDC 规则保持不变。高德对照 [fmz200 AutoNavi](https://github.com/fmz200/wool_scripts/blob/d9154b4564681bb5de175adf5b9b87dcb18362fe/Stash/override/split/partG/AutoNavi.stoverride)，仅在已有 m5.amap.com 解密主机上，对 startup/init 精确路径返回空对象。没有新增解密主机或网络规则。

已通过本地正则边界、响应 jq 结构、开关开闭、单份与合集构建测试。尚未实机验证。大麦我的页卡片和高德启动接口若影响活动入口、首页或启动，请暂时关闭对应复写并反馈命中记录。

## 2026-12-30 · 大麦 2.2.0

对照 [fmz200 wool_scripts](https://github.com/fmz200/wool_scripts/blob/d9154b4564681bb5de175adf5b9b87dcb18362fe/Stash/override/split/partD/Damai.stoverride) 增加精确 AMDC 规则。仅匹配明文 amdc.m.taobao.com:80/amdc/mobileDispatch 的 appkey=23782110，新增 1 个 HTTP 引擎目标。不扩大 HTTPS 解密，不影响不同 appkey。独立 HTTPDNS 复写另有 AMDC 主机拒绝，实际命中与否需要设备日志确认。本次其他应用不变。未实机验证。

## 2026-12-30 · 移除银行复写

下架 Bank 单份及安装入口，合集删除 s3gw.cmbimg.com 解密和 mbappinitads 路径改写。已安装单份的设备请手动停用并移除，合集用户更新后重载。

## 2026-12-30 · HTTPDNS 1.1.0

新增独立系统复写，合并 [your98k](https://github.com/your98k/Rule-Hub/blob/614af83e96a90a0cc722880ef4d6272475b42e64/Stash/HTTPDNSGuard.stoverride) 和 [fmz200](https://github.com/fmz200/wool_scripts/blob/d9154b4564681bb5de175adf5b9b87dcb18362fe/Stash/override/blockHTTPDNS.stoverride) 的过滤规则。[fmz200 许可](upstream/fmz200/LICENSE)。

- 去重并排除 118.89.204.198/23，保留 137 条网络规则。无提前匹配、脚本或 MitM。保留两个关键词、203.107.1.0/24 和微信 DNS 等规则，可能影响共享服务。
- 40 条明文 URL 拒绝规则包括虎牙、微博和 IP 查询路径，限制 HTTP 引擎至 39 个主机端口。排除重复、登录、上报、邮箱配置、消息调度、无效地址和宽泛路径。未启用 HTTPS 版本。
- 通过离线校验，尚未实机验证。异常时停用 HTTPDNS 并重载。原有应用规则与主配置仍可拒绝同类连接。

## 2026-12-28 · 大麦、中国移动 2.1.0

对照 [Rule-Hub 614af83](https://github.com/your98k/Rule-Hub/tree/614af83e96a90a0cc722880ef4d6272475b42e64/Stash)。仅调整这两份复写及其合集内容，未新增解密主机或参数。

- 大麦恢复欢迎页和营销弹窗的路径前缀匹配，覆盖 HTTP、HTTPS 与非数字后缀。保留接口名边界，返回 200 和空对象。
- 中国移动在 app.10086.cn 和 client.app.coc.10086.cn 对 init/startInit、explorePage/getAdverList 返回 404。在后者对 dropsAdverService/getDropsAdverNew、homepagePopup/getSortInfo 返回 200 和空对象。仅对明文 JSON 的 aggregationData 过滤顶部下拉、余额不足推广、悬浮推广及明确标记的广告弹窗。不处理应用层加密内容、登录、签到或 Cookie。
- 已通过离线测试，未实机验证。初始化接口返回 404 可能影响启动、首页配置或活动展示。异常时停用相应复写，或从[上一版](https://github.com/yzzhaophys/Stash-Override/tree/6b6f548)下载对应单份或合集作为本地副本回退。

## 2026-12-27 · 应用参数精简

对照 [Rule-Hub 614af83](https://github.com/your98k/Rule-Hub/tree/614af83e96a90a0cc722880ef4d6272475b42e64/Stash) 和 [nethao 6323c40](https://github.com/nethao/openwrt-shortdrama-adblock/tree/6323c40c88f8e8da84245f3ddd96fdf64e6595b8)。[回退到精简前版本](https://github.com/yzzhaophys/Stash-Override/tree/32cf93e)。

- 14 份升级至 2.1.0。大麦迁入 2.0.0。General、银行、旧订阅兼容文件不变。合集从 51 个参数减至 13 个，248 条规则、45 条模拟响应、43 条响应改写、83 个解密主机，解密范围未扩大。
- 删除私人版额外开关。旧版手动关闭的专项通道和启动拦截将按固定规则执行。拼多多、美团可能影响消息，航旅纵横可能影响行程提醒，字节的全局端口规则还会影响其他应用。保留项可能沿用用户旧设置。
- 小红书广告域名改为默认 REJECT，专属 HTTPDNS 恢复提前拒绝。淘宝、美柚、拼多多对应上游域名默认 REJECT-DROP。哔哩哔哩热搜以及大麦的热词和个人页横幅过滤默认开启。移除原本关闭的高德、美团和小红书搜索改写及红果扩展域名正则。
- 保留已验证的私人增量。小游戏关闭后继续匹配主配置，不加入 DIRECT。已做离线测试，未做手机升级与冷启动测试。

## 2026-12-27 · General 2.1.2

改用原生 UDP 443 规则，删除 quic 快捷脚本和 stun 域名关键词拦截。保留 STUN、QUIC 协议匹配、DNS 和日志设置。

## 2026-12-27 · General 2.1.1

恢复 2.0.1 的 error 日志等级和腾讯、阿里 DoH，保留 2.1.0 的四条固定拒绝规则。

## 2026-12-27 · General 2.1.0

恢复旧版 STUN 和 UDP 443 固定拒绝规则，增加 QUIC 协议匹配。移除参数、日志与 DNS 覆盖、通用 HTTPDNS 规则及 IPv6 规则集替换。更新前请检查主配置的 IPv6 和 HTTPDNS 策略。

## 2026-12-27 · 第二、第三批开屏过滤 2.0.0

对照 [Rule-Hub 614af83](https://github.com/your98k/Rule-Hub/tree/614af83e96a90a0cc722880ef4d6272475b42e64/Stash) 的应用规则与 SplashAdGuard，保留原有选项。可从 [836cd71](https://github.com/yzzhaophys/Stash-Override/tree/836cd71) 回退。

- 第二批更新 8 份。淘宝增加启动接口，闲鱼扩展开屏路径，拼多多补充 HTTP 匹配，小红书清理 loading_img，微博补 SDK 配置，知乎补 commercial_api 路径，哔哩哔哩补漫画开屏，美团补启动接口和广告图。
- 第三批更新 5 份。中国移动补山东欢迎页和广告接口，携程补 scjson 行程广告，粉笔补启动接口，美柚补 axxd，QQ 音乐补 mc 与 monitor 域名。
- 大麦、小宇宙和铁路 12306 保留既有开屏过滤。中国联通保留域名规则，未解密账户和钱包共用的 m.client.10010.com，相关开屏可能仍显示。
- 淘宝、闲鱼的「专属 AMDC」仅针对对应应用标识和明文调度路径。拼多多「专属网关」与美团「Shark 专属通道」涉及共享服务。这四项默认开启。如遇消息或刷新异常，可在对应单份或合集的应用参数中关闭相关项再重载。
- 新增解密主机 guide-acs.m.taobao.com、manga.bilibili.com、img.meituan.net、m.sd.10086.cn。同主机其他 HTTPS 请求也会被解密。合集现有 83 个主机。已通过本地匹配及构建测试，尚未实机验证。

## 2026-12-27 · 开屏过滤第一批 2.0.0

对照 [Rule-Hub 614af83](https://github.com/your98k/Rule-Hub/tree/614af83e96a90a0cc722880ef4d6272475b42e64/Stash)。[回退基线 5ea8b93](https://github.com/yzzhaophys/Stash-Override/tree/5ea8b93)。单份与合集二选一。保留原参数值，已自定义的选项可能不会自动跟随新版默认值。

| 应用 | 新增解密主机 | 过滤与验证重点 |
|---|---|---|
| 京东 | api.m.jd.com、beta-api.m.jd.com、squnit-api.m.jd.com | 识别 basicConfig、start、startup，清理广告字段和倒计时。空查询仅按响应特征处理，未确认是启动请求时可能漏拦。保留应用自身的加密协商，密文响应无法清理。恢复图片尺寸范围、两个主机的私有 TLS 443 规则和 6 个 IP。部分普通图片也可能匹配。若首页异常先查私有 TLS，微信异常可关闭专属 IP 排查 106.39.206.70。 |
| 滴滴 | 无 | getMulti、xpget、getInsActivityV2 与 getPreload 返回空对象。活动和预加载可分别关闭。另含三个通道域名与三个 ASN 的 TCP 25641，端口限制可能影响其他应用。复测叫车、消息、券和行程。 |
| 网易云音乐 | interface0.music.163.com 至 interface9.music.163.com | 限定广告、投放和弹窗路径，恢复双栈备用域名及静默拒绝选项。播放、激励广告或权益异常时停用并对照。未引入会员脚本。 |
| 航旅纵横 | startup.umetrip.com、discardrp.umetrip.com | 两个主机的 /gateway/api/umetrip/native 默认返回 404。路径共用，若行程提醒、首页或启动异常，关闭「启动网关」。保留原有内嵌二进制广告过滤。 |
| 高德地图 | render.amap.com、ai.amap.com | 恢复开屏展示时间和素材时段处理、启动推荐过滤、限定客户端的明文 AMDC 及 53 个精确 IP。仅无域名且目标端口为 80 或 443 时匹配这些 IP。复测导航、地图渲染和淘宝客服。 |

本批增加 17 个解密主机。解密覆盖这些主机的其他 HTTPS 请求，关闭过滤参数仍会保留解密。若不接受对应范围，请停用包含这些主机的复写或合集。不要同时启用新旧版本。未新增远程脚本、比价、Cookie 采集或会员功能。秋风和通用配置保持原样。

离线检查覆盖单份和合集参数、地址清单、路径边界、模拟启动响应和已保留的内嵌脚本。未在手机上安装或实测本批版本，不能据此确认开屏消失或私有通道成功回退。

## 2026-12-27 · 专项拦截默认值

高德、哔哩哔哩、京东、小红书、美团、微博及合集的专属 QUIC 改为默认开启。美团按 mquic-*.meituan.com 匹配所有连接。已有自定义选择仍可保留。专项 IP、私有 TLS、特殊端口按新规范纳入后默认开启。本次没有新增拦截目标、解密主机或脚本。上一版本为 7136340。

## 2026-12-27 · 第二轮开屏复核

基于 [Rule-Hub 614af83](https://github.com/your98k/Rule-Hub/tree/614af83e96a90a0cc722880ef4d6272475b42e64/Stash) 和 [网易云广告脚本](https://github.com/your98k/Rule-Hub/blob/614af83e96a90a0cc722880ef4d6272475b42e64/Script/NeteaseMusic.ads.js) 的接口定义。回退基线为 0b76c39。无新增解密主机、脚本或路由改动，秋风保持原样。

| 应用 | 处理 | 验证边界 |
|---|---|---|
| 京东 1.4.1 | 原尺寸图片及视频素材路径增加 HTTP 匹配。沿用原主机与目录，不扩大到号码子域或核心 API | 更新前一次启动无广告。仅观察到域名，无法判定具体素材。继续关注同尺寸正常竖图与视频 |
| 滴滴 1.0.5 | 保留原版。没有清空 getMulti、xpget、getInsActivityV2 或 getPreload | 本次启动无广告，历史记录显示偶发。重测时同时检查首页、领券与行程 |
| 网易云音乐 1.1.1 | 现有 interface 主机的 /api/ad/get 使用 code 200 与空 ads 对象。保留其他原有 HTTPS 广告匹配 | 未新增数字子域，未扩大到通用投放、播放或权益路径。需验证启动、播放和激励广告 |
| 航旅纵横 1.0.3 | 补齐礼遇素材 /fs/advert/polite 的 HTTP 匹配。保留首页明确广告区块过滤 | 未拒绝 startup 和 discardrp 的共用 native 网关。启动广告仍可能遗漏，需核对行程提醒 |

新版仅完成离线验证。手机端未安装网易云音乐和航旅纵横。测试不包含实际网络响应、缓存或启动耗时。HTTP 规则只对进入 Stash HTTP 引擎的请求有效。

## 2026-12-27 · 开屏广告过滤

参考 [Rule-Hub 614af83](https://github.com/your98k/Rule-Hub/tree/614af83e96a90a0cc722880ef4d6272475b42e64/Stash)。小红书 1.5.0 补充异步选片、资源清单、开屏接口和排期字段清理。拼多多 1.3.0 增加两个 API 主机的开屏路径。京东 1.4.0 扩充竖图尺寸，视频目录返回 404。淘宝 1.2.0 扩展指定 HEIC 图片规格与 WebP 路径。中国移动 1.1.0 补充广告接口主机，保留启动初始化响应。

合集从 58 个解密主机增至 62 个，Mock 从 24 条增至 29 条。未修改路由、脚本或其他应用。离线检查使用 Ruby 和 jq，冷启动及实际业务仍需手机验证。

## 2026-12-27 · 应用专项过滤

对照 [Rule-Hub 614af83](https://github.com/your98k/Rule-Hub/tree/614af83e96a90a0cc722880ef4d6272475b42e64/Stash)，更新高德、哔哩哔哩、京东、美团、小红书、微博、闲鱼及合集。新增 10 条专属 HTTPDNS，24 条限定域名的 QUIC 和 1 条美团 mquic 域名规则，以及 11 条广告过滤。未新增 IP、特殊端口、脚本或解密主机。已离线核对参数，待手机验证。

## 2026-12-27 · General 2.0.1

「放行 IPv6」改名为「拦截 IPv6」。默认开启，关闭后按原规则分流。保留参数键和选项值，已有选择的实际效果不变。

## 2026-12-27 · General 与 ByteDance 2.0.0

General 2.0.0 保留 error 日志等级和腾讯、阿里 DoH。请放在应用复写下方。主配置需提供 R-httpdns-cn，并以 REJECT 引用 R-ipv6-all。PCDN 和通用拒绝列表由主配置管理。

升级前请停用旧 IPv6-Fallback。General 的「放行 IPv6」默认关闭，会将 R-ipv6-all 替换为 ::/0。需要沿用原放行效果时请选择开启，使用 2001:db8::1/128 占位，其他 IPv6 按既有规则分流。此选项不更改 DNS 解析或节点设置。

General 和 ByteDance 的 HTTPDNS 策略分别选择 REJECT（默认）或 REJECT-DROP，均不提前匹配。若规则重叠，以先命中的规则为准。两个 UDP 443 开关都对所有应用生效，要解除这两处限制需同时关闭。主配置仍可能拦截。

ByteDance 2.0.0 合并了 [nethao 的 38 条上游规则](https://github.com/nethao/openwrt-shortdrama-adblock/blob/6323c40c88f8e8da84245f3ddd96fdf64e6595b8/rules/shortdrama-adblock.yaml) 和原版专项规则，保留 3 个 MitM 主机及抖音路径过滤。另保留 dig.zjurl.cn。单份和 AdBlock 二选一。

新增开关默认开启。特殊端口会拦截所有应用的 TCP 和 UDP 8658、8900、9681。专属 HTTPDNS 组含 TNC、三个 IPv4 网段或地址、一个 IPv6 网段，可能覆盖其他业务。放行全局 IPv6 后该组仍有效。抖音翻页异常时可单独关闭「推广与第三方资源」排查 klink。关闭上游核心正则不会停用原有专项规则。

同步 AdBlock。已完成离线检查，尚未在手机验证新版。

## 2026-12-26 · 恢复 IPv6-Fallback 1.0.0

恢复原版独立复写及安装链接。启用后普通 IPv6 流量按主配置继续分流。

## 2026-12-26 · General 1.1.2

移除两个字节 HTTPDNS 域名和 R-httpdns-cn 的 pre-matching，保留 REJECT。应用复写保持不变。

## 2026-12-26 · 移除 IPv6-Fallback

删除独立的 IPv6 控制复写和安装入口。IPv6 由主配置管理。已安装的旧副本请在 Stash 中移除。General 和应用过滤规则保持不变。

## 2026-12-26 · General 1.1.1

将 R-httpdns-cn 改为 REJECT，保留 pre-matching。两条字节 HTTPDNS 规则原本已使用 REJECT。

## 2026-12-26 · General 1.1.0

保留 HTTPDNS 提前拒绝，增加日志等级、腾讯与阿里 DoH、STUN、UDP 443、PCDN 和通用拒绝规则。更新将替换默认 DNS 服务器列表。未改动 IPv6、局域网直连和应用去广告复写。

## 2026-12-26 · General 1.0.0

新增独立系统复写，提前匹配 R-httpdns-cn 并补充 dig.bdurl.net 和 dig.zjurl.cn。放在应用复写下方。未改动应用单份和合集。

## 2026-12-26 · HTTPDNS 统一由通用配置管理

ByteDance 1.2.1、京东 1.3.1、美团 1.1.1 和小红书 1.4.1 移除应用 HTTPDNS 开关及 12 条规则，合集同步移除。原广告过滤和解密范围保持不变。以前手动开启的拦截在更新后由通用配置决定。

## 2026-12-26 · 京东 1.3.0、美团 1.1.0、小红书 1.4.0

三份单独复写和合集新增独立的 HTTPDNS 开关，默认关闭。开启后分别提前拒绝 2、6、2 个精确域名。未增加解密、脚本、IP 或协议规则。

## 2026-12-26 · ByteDance 1.2.0

新增「拦截字节 HTTPDNS」，单份和合集默认关闭。开启后仅提前拒绝 dig.bdurl.net 和 dig.zjurl.cn。关闭后继续按主配置处理，不强制直连。尚未确认该开关对阅读页横幅的影响。

## 2026-12-26 · ByteDance 1.1.2

共享资源拦截默认开启，覆盖 byteactivity.com 及其子域名、sf3-ttcdn-tos.pstatp.com 和 lf-cdn-tos.bytescm.com。保留关闭选项和两条 novelapp 精确拦截。旧订阅可能保留原选择。尚未确认这三条能消除阅读页底部的小游戏横幅。

## 2026-12-26 · ByteDance 1.1.1

针对番茄小说翻页视频，仅拦截 `v5-ex-novelapp.fqnovelvod.com` 和 `v5-se-ex-mc-novelapp.fqnovelvod.com`，沿用广告拦截方式。临时测试时短剧正常，未观察到这两个域名的新请求，广告来源仍待确认。

## 2026-12-26 · ByteDance 1.1.0

移除 13 条强制直连，合并重复贴片规则，移除 zlink.ugsdk.cn 的解密与路径过滤。抖音保留 3 个解密主机和 1 条广告路径过滤。去广告复写不指定网络出口。is.snssdk.com 和 zlink.ugsdk.cn 是否被拦截由主配置决定。

小游戏、埋点过滤默认开启，共享资源、红果扩展默认关闭。关闭某组后，该组不再匹配。旧版小游戏直连选项已移除，曾选择放行的用户请在更新后关闭「拦截小游戏试玩」。

## 2026-12-26 · ByteDance 1.0.0

原抖音、番茄小说和红果短剧合并为 ByteDance。使用单份时，请先停用 Douyin 和 FanqieNovel，再安装 ByteDance 并检查参数。旧地址保留原版，不会自动迁移。使用 AdBlock 合集时只需更新合集。

保留抖音 4 个解密主机和 2 条广告路径过滤，zlink 仅处理 /ad/。广告与埋点分开设置。红果扩展拦截默认关闭，开启后可能影响登录及播放。未引入额外脚本或网络策略。

## 2026-12-26 · 番茄小说 2.0.1

修复番茄单份和去广告合集的参数表单，恢复 Stash 支持的 arguments-version 1。规则保持不变。从 1.5.0 升级如提示补充参数，请重新选择小游戏拦截方式并保存。

## 2026-12-26 · 番茄小说 2.0.0

以 [Rule-Hub DragonRead 2.0.0](https://github.com/your98k/Rule-Hub/blob/883c408797fa3bd6bc219bea29c39236537491b4/Stash/DragonRead.stoverride) 为基础，移除两条 HTTPDNS 规则。单份保留 13 条直连、72 条广告及埋点策略、5 条小游戏策略。覆盖原有红果共享广告域名，不增加解密、脚本、QUIC 或 IPv6 策略。

广告和小游戏默认提前拒绝。更新后请核对自定义参数，特别是小游戏直连选项。共享域名可能影响抖音、红果和激励广告。单份拦截整个 zlink.ugsdk.cn，和抖音单份同时启用时可能阻止非广告请求。合集保留抖音原有的 /ad/ 路径过滤，去掉该整域拦截。

## 2026-12-25 · 番茄与红果 1.5.0

补齐广告接口数字编号、机房后缀、穿山甲 SDK 和 DSP 域名变体。保留小游戏试玩开关，沿用阅读广告视频规则。未修改 IPv6、QUIC 或 HTTPDNS 策略。

## 2026-12-25 · 番茄与红果 1.4.0

增加四条小游戏试玩过滤规则，默认开启。若影响内置游戏或任务，请关闭对应参数。保留开发者素材。未新增解密或脚本。

## 2026-12-24 · IPv6 兼容性

移除番茄专项修复订阅。抖音与番茄统一使用 System/IPv6-Fallback.stoverride。已安装的旧专项修复请在设备上移除，应用去广告保持不变。

## 2026-12-24 · System

新增 IPv6-Fallback 1.0.0，单独提供 IPv6 全局拒绝例外。

## 2026-12-24 · 番茄规则迁移

番茄去广告 1.3.2 接管 frontier100-toutiao-lq.fqnovel.com 的精确拒绝，专项修复 1.0.2 仅保留六条直连。合集现有 71 条路由。请先更新去广告单份或合集，再更新专项修复。

## 2026-12-24 · 域名专项复核

京东 1.2.1、微博 1.2.1、番茄与红果 1.3.1 新增 10 个精确广告主机，合集共 70 条路由。未增加解密范围、联网脚本或通用网络策略。已通过离线测试，待实机核对。

## 2026-12-24 · 初始版本

27 份复写增加项目主页和文件详情链接，首页支持逐项一键安装。

首次合并 25 份应用复写。番茄、小红书采用私人版 1.3.0。番茄专项修复 1.0.1 单独提供。合集包含 60 条路由、25 条模拟响应、44 条响应改写和 3 个内嵌脚本。12 项参数按应用区分。
