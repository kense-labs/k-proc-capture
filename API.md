# 限额输出采集接口

导入名为 `proc_capture`。

## 公开类型与函数

- `struct Child { id: i64 = 0, status: i32 = -1, closed: bool = false }`
- `capture_diagnostic(rc: i64) -> const u8[:]` — 将返回码映射为错误诊断描述。
- `argv_valid(argv: const u8[:]) -> bool` — 校验双 NUL 结尾的参数缓冲区格式。
- `is_running(child: Child&) -> bool` — 判断子进程句柄是否处于运行且未关闭状态。
- `is_closed(child: Child&) -> bool` — 判断子进程是否已回收关闭。
- `exit_status(child: Child&) -> i32` — 返回子进程退出码（未回收前为 `-1`）。
- `start(argv: const u8[:], input: const u8[:], child: Child&) -> bool` — 启动子进程并将句柄所有权移交至 `child`。
- `finish(child: Child&, stop: bool) -> bool` — 回收子进程句柄；`stop` 为真时先发送 `SIGKILL`。
- `collect_output(child: Child&, limit: i64, timeout_ms: i64, out: u8[>..]&, err: u8[>..]&) -> i64` — 在共享字节限额与超时内采集标准输出和标准错误。
- `capture_run(argv: const u8[:], input: const u8[:], limit: i64, timeout_ms: i64, out: u8[>..]&, err: u8[>..]&, status_out: i32&) -> i64` — 组合 `start` 与 `collect_output` 的一步采集接口。

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为限额输出采集构造最小有效进程描述与事件，调用 collect_output。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
