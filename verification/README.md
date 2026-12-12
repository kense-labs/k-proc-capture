# 有限域契约验证

- 实现提交 `6dcf8cfbc96388e6ba94b95e64b8a92a8d2f7992`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为K 标准库创建子进程，交替读出两条管道，共享新增输出字节预算。超时、超额、无效预算或读取失败不追加，终止并回收直接子进程。非零退出仍交付状态与内容。空输入继承父进程 stdin。单一持有者，不支持复制句柄或并发调用。每轮最多额外读取 16 KiB，不保证后代进程清理或精确超时时刻。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 16 个，为假的有 16 个。
- 输入边界为四种真实 K 子程序行为和预算 0–7，核对独立字节表、两个输出前缀、退出状态、句柄失效和重复回收。端到端另测双管道 200000 字节、超额、超时、非法预算和重放。
- 契约文件 SHA-256 为 `75e44a0b706ad02a6ffa4ef2df5f55a14d566dbb998cd985182727a52d0f96a0`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `stdout.len > limit - stderr.len` 改为 `stdout.len >= limit - stderr.len` 后，第 2 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
