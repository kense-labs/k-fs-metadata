# k-fs-metadata

K0108 · 元数据读取 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

读取可信 POSIX 根目录下单个项目的类型、权限、字节数、修改秒及链接标志，可选跟随指向根内的符号链接。错误不覆盖目标。假设检查期间路径未变，非原子快照，不提供对抗并发替换的隔离；标准库修改时间 -1 无法区分错误和纪元前一秒。

## 使用与验证

在消费项目运行 `k add kense-labs/k-fs-metadata` 和 `k lock`，然后在源码中使用 `import fs_metadata;`。

[实现](fs_metadata.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

0–7 字节文件、八种名称和两种链接策略，核对文件、目录、链接、空项、越界路径及失败保留。端到端另测指定修改时间、外部链接、断链、空文件、非 root 权限拒绝和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
