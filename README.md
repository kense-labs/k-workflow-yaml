# k-workflow-yaml

K0941 · 工作流语义模型 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

提取 kact 纯 K YAML 和工作流语义模型，校验事件、步骤、依赖名和环。最多 32 个普通作业，输出名称、步骤数和依赖掩码。ready 根据完成、失败和取消状态给出下一组可派发任务，不执行脚本，不展开矩阵或复用工作流。解析失败保留调用方的计划。

## 使用与验证

在消费项目运行 `k add kense-labs/k-workflow-yaml` 和 `k lock`，然后在源码中使用 `import workflow_yaml;`。

[实现](workflow_yaml.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三个任务中前两个各取未完成、成功、失败，第三个有四种依赖组合，另有取消开关。共 72 个输入图与状态，独立判据检查第三个任务能否派发和已完成任务不重复派发。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
