# 有限域契约验证

- 实现提交 `bb24df1a04f1215d9695cae9186d89f0870e29a2`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为LZMA (.lzma) 13 字节头解析（校验 props < 225 解码 lc/lp/pb、字典大小与输出大小）及受限滑动窗口解码，严防解压炸弹。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 9 个，为假的有 23 个。
- 输入边界为覆盖 props 合法/越界 (>=225)、字典大小下限 (<4096) 与输出预算限制共 32 组样本。
- 契约文件 SHA-256 为 `5e148a68f44c972c9b91bddde47dd2c1c404e2777fd9d882ce0df47329cd5d49`。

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

在临时副本把 `if props >= 225 {` 改为 `if props >= 256 {` 后，第 28 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
