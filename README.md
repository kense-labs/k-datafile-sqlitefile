# k-datafile-sqlitefile

K1921 · 数据库文件检查 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

SQLite 3 数据库文件头解析器，校验 16 字节魔数 "SQLite format 3\0"、页大小 (512..65536 2的幂) 与格式版本，截断时报告最后可读偏移。

## 架构与安装

根门面 [`datafile_sqlitefile.k`](datafile_sqlitefile.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import datafile_sqlitefile;`：

```sh
k add kense-labs/k-datafile-sqlitefile --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](datafile_sqlitefile.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：魔数、页大小、格式版本与截断缓冲共 16 组 SQLite 文件头验证。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
