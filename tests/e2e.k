import std;
import workflow_yaml from "..";
fn main() {
    let doc = "on: push\njobs:\n  build:\n    runs-on: linux\n    steps:\n      - run: compile\n      - run: test\n  lint:\n    runs-on: linux\n    steps:\n      - run: lint\n  deploy:\n    needs: [build, lint]\n    steps:\n      - run: send\n";
    var plan = workflow_yaml::Plan { .. };
    assert(workflow_yaml::load_workflow(doc, "push", plan) == 0 && plan.count == 3 && plan.names[0][..] == "build" && plan.steps[0] == 2);
    assert(workflow_yaml::ready(plan, 0, 0, false) == 3);
    assert(workflow_yaml::ready(plan, 1, 0, false) == 2);
    assert(workflow_yaml::ready(plan, 3, 0, false) == 4);
    assert(workflow_yaml::ready(plan, 3, 1, false) == 0 && workflow_yaml::ready(plan, 3, 0, true) == 0);
    var independent = workflow_yaml::Plan { .. }; assert(workflow_yaml::load_workflow(doc, "push", independent) == 0);
    assert(workflow_yaml::load_workflow(doc, "pull_request", plan) == 2 && plan.count == 3);
    let cycle = "on: push\njobs:\n  a: { needs: b, steps: [{ run: ok }] }\n  b: { needs: a, steps: [{ run: ok }] }\n";
    let err = workflow_yaml::load_workflow(cycle, "push", plan);
    assert(workflow_yaml::yaml_diagnostic(err) == "dependency cycle" && plan.count == 3);
    assert(workflow_yaml::load_workflow("jobs: []", "", plan) != 0);
    assert(workflow_yaml::ready(independent, 3, 0, false) == 4);
    print("E2E OK");
}
