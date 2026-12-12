# k-proc-capture

K0127 · 限额输出采集 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

K 标准库创建子进程，交替读出两条管道，共享新增输出字节预算。超时、超额、无效预算或读取失败不追加，终止并回收直接子进程。非零退出仍交付状态与内容。空输入继承父进程 stdin。单一持有者，不支持复制句柄或并发调用。每轮最多额外读取 16 KiB，不保证后代进程清理或精确超时时刻。

## 使用与验证

在消费项目运行 `k add kense-labs/k-proc-capture` 和 `k lock`，然后在源码中使用 `import proc_capture;`。

[实现](proc_capture.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四种真实 K 子程序行为和预算 0–7，核对独立字节表、两个输出前缀、退出状态、句柄失效和重复回收。端到端另测双管道 200000 字节、超额、超时、非法预算和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
