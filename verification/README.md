# 有限域契约验证

- 实现提交 `e816e0b4bc60a6553fe78c6560ed237d5b8a2dc8`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为XXH32 无种子流式摘要，输出大端字节。独立参考为 xxhash 4.1.0。
- [独立判据及枚举](model.k) 生成 52 个观察值，期望为真的有 26 个，为假的有 26 个。
- 输入边界为26 个长度（0 至 5000）输入字节为索引模 251，每项均核对中点分段和首位翻转的错误向量。
- 契约文件 SHA-256 为 `a2f12238be5c17ed43b370bceb617c320e8220c40b7ab5032036b98d38dd72b1`。

## 结果

```text
states: 103 generated, 52 distinct, 0 left on queue, depth 2
actions (times enabled): Done=51 Evaluate=51
VERDICT: PASS
states: 105 generated, 53 distinct, 0 left on queue, depth 2
actions (times enabled): Done=52 Evaluate=52
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `            h.lanes[j] = rotl(v, 13) * P1; } } }` 改为 `            h.lanes[j] = rotl(v, 12) * P1; } } }` 后，第 10 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
