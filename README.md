# k-digest-xxhash

K0303 · 快速内容指纹 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

XXH32 无种子流式摘要，输出大端字节。独立参考为 xxhash 4.1.0。

## 架构与安装

公开接口与实现位于 [`digest_xxhash.k`](digest_xxhash.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import digest_xxhash;`：

```sh
k add kense-labs/k-digest-xxhash --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](digest_xxhash.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：26 个长度（0 至 5000）输入字节为索引模 251，每项均核对中点分段和首位翻转的错误向量。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
