# Stash 复写

[下载去广告合集](Collection/AdBlock.stoverride) · [单独选择应用](Override/) · [番茄专项修复](Fix/Fanqie.stoverride)

在 Stash 添加远程复写时，复制以下链接地址。

- [去广告合集](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Collection/AdBlock.stoverride)
- [番茄专项修复](https://raw.githubusercontent.com/yzzhaophys/Stash-Override/main/Fix/Fanqie.stoverride)

合集与单份二选一。合集包括 25 份复写，启用后涉及 59 个 HTTPS 解密主机，覆盖同主机的其他请求。只需部分应用时优先选单份。原有应用参数独立命名，切换到合集后请重新检查参数。番茄专项修复可另行启用，放在 IPv6 拒绝规则之前。合集尚未经过全量实机验证。

## 维护

编辑 Override 下的独立文件后运行 ruby build.rb 生成合集，或推送到 main 后由 Actions 自动构建。构建不直接拉取上游。合并上游前检查敏感接口、解密清单和脚本。发布前在设备上验证正常业务。

上游为 [your98k/Rule-Hub](https://github.com/your98k/Rule-Hub/tree/435228b690eaa918e8175cbe15e5d9a6537a73ba)，私人维护者 yzzhao。图标来自 [luestr/IconResource](https://github.com/luestr/IconResource)。保留各文件来源信息，仅供学习研究与个人自用，请勿商用。
