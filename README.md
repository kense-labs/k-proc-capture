# k-proc-capture

K0127 · 限额输出采集 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

K 标准库创建子进程，交替读出两条管道，共享新增输出字节预算。超时、超额、无效预算或读取失败不追加，终止并回收直接子进程。非零退出仍交付状态与内容。空输入继承父进程 stdin。单一持有者，不支持复制句柄或并发调用。每轮最多额外读取 16 KiB，不保证后代进程清理或精确超时时刻。

## 架构与安装

公开接口与实现位于 [`proc_capture.k`](proc_capture.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import proc_capture;`：

```sh
k add kense-labs/k-proc-capture --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](proc_capture.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四种真实 K 子程序行为和预算 0–7，核对独立字节表、两个输出前缀、退出状态、句柄失效和重复回收。端到端另测双管道 200000 字节、超额、超时、非法预算和重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
