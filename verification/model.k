import std;
import workflow_yaml from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for shape in 4 {
        let needs = if shape == 0 { "" } else if shape == 1 { "needs: a, " } else if shape == 2 { "needs: b, " } else { "needs: [a,b], " };
        let text = str("on: push\njobs:\n  a: {steps: [{run: a}]}\n  b: {steps: [{run: b}]}\n  c: {", needs, "steps: [{run: c}]}\n");
        var plan = workflow_yaml::Plan { .. };
        let ok = workflow_yaml::load_workflow(text, "push", plan) == 0;
        for a in 3 { for b in 3 { for cancel in [false, true] {
            let done = (if a != 0 { 1 } else { 0 }) + (if b != 0 { 2 } else { 0 });
            let failed = (if a == 2 { 1 } else { 0 }) + (if b == 2 { 2 } else { 0 });
            let expected = !cancel && (shape == 0 || (shape == 1 && a == 1) || (shape == 2 && b == 1) || (shape == 3 && a == 1 && b == 1));
            let jobs = workflow_yaml::ready(plan, done, failed, cancel);
            law(k, expected, (jobs & 4) != 0, ok && plan.count == 3 && (jobs & done) == 0 && (!cancel || jobs == 0)); k += 1;
        } } }
    }
}
