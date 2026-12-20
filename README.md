# k-workflow-yaml

K0941 · 工作流语义模型 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

提取 kact 纯 K YAML 和工作流语义模型，校验事件、步骤、依赖名和环。最多 32 个普通作业，输出名称、步骤数和依赖掩码。ready 根据完成、失败和取消状态给出下一组可派发任务，不执行脚本，不展开矩阵或复用工作流。解析失败保留调用方的计划。

## 架构与安装

根门面 [`workflow_yaml.k`](workflow_yaml.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import workflow_yaml;`：

```sh
k add kense-labs/k-workflow-yaml --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](workflow_yaml.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三个任务中前两个各取未完成、成功、失败，第三个有四种依赖组合，另有取消开关。共 72 个输入图与状态，独立判据检查第三个任务能否派发和已完成任务不重复派发。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
