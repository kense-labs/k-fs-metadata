# k-fs-metadata

K0108 · 元数据读取 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

读取可信 POSIX 根目录下单个项目的类型、权限、字节数、修改秒及链接标志，可选跟随指向根内的符号链接。错误不覆盖目标。假设检查期间路径未变，非原子快照，不提供对抗并发替换的隔离；标准库修改时间 -1 无法区分错误和纪元前一秒。

## 架构与安装

公开接口与实现位于 [`fs_metadata.k`](fs_metadata.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_metadata;`：

```sh
k add kense-labs/k-fs-metadata --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_metadata.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：0–7 字节文件、八种名称和两种链接策略，核对文件、目录、链接、空项、越界路径及失败保留。端到端另测指定修改时间、外部链接、断链、空文件、非 root 权限拒绝和重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
