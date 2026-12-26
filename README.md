# Stash 复写

在 iPhone 上用 Safari 点「一键安装」。如未唤起 Stash，长按「复制地址」复制链接，在 Stash 中添加远程复写。已用相同远程地址安装的复写只需更新。

合集与单份二选一。合集包括 24 份复写，启用后涉及 58 个 HTTPS 解密主机，覆盖同主机的其他请求。只需部分应用时优先选单份。原有应用参数独立命名，切换到合集后请重新检查参数。合集尚未经过全量实机验证。

| 复写 | Stash | 远程地址 |
|---|---|---|
| [去广告合集](Collection/AdBlock.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Collection/AdBlock.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Collection/AdBlock.stoverride) |

## System 系统复写

| 复写 | Stash | 远程地址 |
|---|---|---|
| [General · DNS 与通用拦截](System/General.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/System/General.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/System/General.stoverride) |
| [停用 IPv6 全局拦截](System/IPv6-Fallback.stoverride) | [一键安装](https://link.stash.ws/install-override/raw.githubusercontent.com/yzzhaophys/Stash-Override/main/System/IPv6-Fallback.stoverride) | [复制地址](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/System/IPv6-Fallback.stoverride) |

**General 1.1.1** 在 Stash 覆写列表中放在应用单份或 AdBlock 合集下方，保存并重新加载。只启用一份 General。需要主配置提供 `R-httpdns-cn`、`R-pcdn`、`R-pcdn-ip`、`R-reject`、`R-reject-ip` 和 `R-ads-misc`。

更新后日志等级为 error，默认 nameserver 列表替换为腾讯和阿里 DoH。拦截 STUN、域名含 stun 的连接及所有 UDP 443 流量。HTTPDNS 在提前匹配阶段拒绝，包含两个字节域名及通用列表中的微信 DNS。PCDN 和通用拒绝规则按普通顺序匹配。IPv6 仍由主配置与独立系统复写管理。

**停用 IPv6 全局拦截** 仅适用于使用 R-ipv6-all 拒绝 IPv6 的配置。替换该规则集，保留文档示例地址 2001:db8::1/128 作为占位。其他 IPv6 地址按原分流规则处理，仍可能命中其他拒绝规则。不会开启系统 IPv6，也不会强制直连。停用后恢复原策略。独立安装，不含在去广告合集中。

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

## 2026-12-26 · ByteDance 1.2.1

HTTPDNS 统一由通用配置管理，包括应用专属解析域名。单份与合集均不添加相关开关、拒绝规则或脚本改写。上游更新时仅记录覆盖差异。，单份和合集默认关闭。开启后仅提前拒绝 dig.bdurl.net 和 dig.zjurl.cn。关闭后继续按主配置处理，不强制直连。尚未确认该开关对阅读页横幅的影响。

移除 13 条强制直连，合并重复贴片规则，移除 zlink.ugsdk.cn 的解密与路径过滤。抖音保留 3 个解密主机和 1 条广告路径过滤。去广告复写不指定网络出口。is.snssdk.com 和 zlink.ugsdk.cn 是否被拦截由主配置决定。

共享资源、小游戏和埋点过滤默认开启，红果扩展默认关闭。旧订阅更新后请核对「共享资源拦截」，设备可能保留此前的关闭选择。关闭某组后，该组不再匹配。旧版小游戏直连选项已移除，曾选择放行的用户请在更新后关闭「拦截小游戏试玩」。

原抖音、番茄小说和红果短剧合并为 ByteDance。使用单份时，请先停用 Douyin 和 FanqieNovel，再安装 ByteDance 并检查参数。旧地址保留原版，不会自动迁移。使用 AdBlock 合集时只需更新合集。

## 应用去广告复写更新规范

应用复写只负责广告和可选的推广、埋点过滤。主配置管理直连、代理和出口选择，通用策略管理 IPv6、QUIC、HTTPDNS 等网络行为。此规范适用于在用单份和合集，系统复写单独维护。

HTTPDNS 统一由通用配置管理，包括应用专属解析域名。单份与合集均不添加相关开关、拒绝规则或脚本改写。上游更新时仅记录覆盖差异。

1. **同步上游**。保留原件，逐项对照上游、现用单份和主配置。只合并过滤逻辑，剔除强制直连、代理指定、IP 分流及协议控制。发现通用策略缺口时单独记录。域名含有 quic 等字样时，按实际用途判断。上游明确用于拦截广告的拒绝规则，未实测误伤时默认继承，不因推测删减。共享资源可保留关闭选项。确认误伤后收窄范围并记录复现条件。保留已审查的私人增量，继续排除网络策略。
2. **检查开关**。关闭过滤后，该组规则不再匹配，让请求继续按主配置处理。不得用 DIRECT、代理组或脚本代替关闭。主配置仍可能拒绝该请求。
3. **验证更新**。检查上下游规则冲突、共享域名、解密范围及每个参数的可选值。分别测试广告命中、正常业务和关闭后的回退。记录未实测项。旧订阅兼容文件不进入合集。
4. **同步发布**。运行 `ruby build.rb` 检查在用单份并重新生成合集，核对差异后同步发布。记录版本、覆盖变化、误伤风险和参数迁移提示。

## 维护

编辑 Override 下的独立文件后运行 ruby build.rb 生成合集，或推送到 main 后由 Actions 自动构建。构建不直接拉取上游。合并上游前检查敏感接口、解密清单和脚本。发布前在设备上验证正常业务。

上游为 [your98k/Rule-Hub](https://github.com/your98k/Rule-Hub/tree/435228b690eaa918e8175cbe15e5d9a6537a73ba)，私人维护者 yzzhao。ByteDance 图标来自 [LobeHub](https://github.com/lobehub/lobe-icons)，其他图标来自 [luestr/IconResource](https://github.com/luestr/IconResource)。保留各文件来源信息，仅供学习研究与个人自用，请勿商用。
