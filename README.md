# k-archive-lzma

K0292 · 字典压缩 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

LZMA (.lzma) 13 字节头解析（校验 props < 225 解码 lc/lp/pb、字典大小与输出大小）及受限滑动窗口解码，严防解压炸弹。

## 架构与安装

根门面 [`archive_lzma.k`](archive_lzma.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_lzma;`：

```sh
k add kense-labs/k-archive-lzma --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_lzma.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖 props 合法/越界 (>=225)、字典大小下限 (<4096) 与输出预算限制共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
