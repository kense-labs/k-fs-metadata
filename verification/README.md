# 有限域契约验证

- 实现提交 `d9f1a80956c3d5037987a88f61a02e743beb74a1`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为读取可信 POSIX 根目录下单个项目的类型、权限、字节数、修改秒及链接标志，可选跟随指向根内的符号链接。错误不覆盖目标。假设检查期间路径未变，非原子快照，不提供对抗并发替换的隔离；标准库修改时间 -1 无法区分错误和纪元前一秒。
- [独立判据及枚举](model.k) 生成 128 个观察值，期望为真的有 48 个，为假的有 80 个。
- 输入边界为0–7 字节文件、八种名称和两种链接策略，核对文件、目录、链接、空项、越界路径及失败保留。端到端另测指定修改时间、外部链接、断链、空文件、非 root 权限拒绝和重放。
- 契约文件 SHA-256 为 `f22e9a7c66bd3defe35df937996002cd8b75d1733b773556c0b1aae33458090c`。

## 结果

```text
states: 255 generated, 128 distinct, 0 left on queue, depth 2
actions (times enabled): Done=127 Evaluate=127
VERDICT: PASS
states: 257 generated, 129 distinct, 0 left on queue, depth 2
actions (times enabled): Done=128 Evaluate=128
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `raw == 3 && follow` 改为 `raw == 3 && !follow` 后，第 2 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
