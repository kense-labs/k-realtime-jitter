# k-realtime-jitter

K0546 · 抖动缓冲 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

有界 RTP 抖动缓冲：支持乱序重排、重复包与迟到包丢弃、连续帧按序释放及超容量显式丢包策略。

## 架构与安装

根门面 [`realtime_jitter.k`](realtime_jitter.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import realtime_jitter;`：

```sh
k add kense-labs/k-realtime-jitter --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](realtime_jitter.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：期望播放序号、到达包序号（迟到/连续/乱序/超窗/重复）与缓冲上限组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
