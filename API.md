# 快速内容指纹接口草案

建议导入名为 `digest_xxhash`。以下为讨论用伪签名，未承诺 K ABI。

```text
xxh32_init(seed: u32) -> State
xxh32_reset(h: State&, seed: u32)
update_hash(h: State&, s: const u8[:])
finish_u32(h: State&) -> u32
finish(h: State&) -> u8[4]
xxh32(s: const u8[:]) -> u8[4]
xxh32_with_seed(s: const u8[:], seed: u32) -> u8[4]
xxh32_u32(s: const u8[:], seed: u32) -> u32
xxh64_u64(s: const u8[:], seed: u64) -> u64
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 字节序列与算法参数，首个夹具使用「为快速内容指纹构造最小有效字节序列与算法参数，调用 update_hash。对照组覆盖空输入、abc 和跨块边界输入」 |
| 成功 | 返回指纹或校验结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。未知算法不得自动降级 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
