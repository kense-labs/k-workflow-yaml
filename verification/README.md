# 有限域契约验证

- 实现提交 `78ea5b2316bcbc8bef7e3774f53d86d92d1bdbaf`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为提取 kact 纯 K YAML 和工作流语义模型，校验事件、步骤、依赖名和环。最多 32 个普通作业，输出名称、步骤数和依赖掩码。ready 根据完成、失败和取消状态给出下一组可派发任务，不执行脚本，不展开矩阵或复用工作流。解析失败保留调用方的计划。
- [独立判据及枚举](model.k) 生成 72 个观察值，期望为真的有 16 个，为假的有 56 个。
- 输入边界为三个任务中前两个各取未完成、成功、失败，第三个有四种依赖组合，另有取消开关。共 72 个输入图与状态，独立判据检查第三个任务能否派发和已完成任务不重复派发。
- 契约文件 SHA-256 为 `b3615b40accca81bb99234777b38c6442778dda96c8e454a8c6363ba1fdbfbe8`。

## 结果

```text
states: 143 generated, 72 distinct, 0 left on queue, depth 2
actions (times enabled): Done=71 Evaluate=71
VERDICT: PASS
states: 145 generated, 73 distinct, 0 left on queue, depth 2
actions (times enabled): Done=72 Evaluate=72
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `(deps & failed) == 0` 改为 `(deps & failed) != 0` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
