namespace workflow_yaml;
import std;
import .internal.val;
import .internal.yaml;
import .internal.model;
struct Plan {
    count: i64           = 0,
    names: u8[..128][32] = [""; 32],
    needs: i64[32]       = [0; 32],
    steps: i64[32]       = [0; 32],
}
inline fn yaml_diagnostic(status: i64) -> const u8[:] {
    if status == 0 { return "ok"; } if status == 1 { return "invalid workflow"; }
    if status == 2 { return "event mismatch"; } if status == 3 { return "invalid job or dependency"; }
    return "dependency cycle";
}
// Bits in done include failed jobs. A failed prerequisite never enables a successor.
fn ready(plan: const Plan&, done: i64, failed: i64, cancelled: bool) -> i64 {
    if cancelled || plan.count < 1 || plan.count > 32 || (failed & done) != failed { return 0; }
    var mask = 0;
    for i in plan.count {
        let deps = plan.needs[i]; let bit = 1 << i;
        if (bit & done) == 0 && (deps & done) == deps && (deps & failed) == 0 { mask |= bit; }
    }
    return mask;
}
fn load_workflow(text: const u8[:], event: const u8[:], out: Plan&) -> i64 {
    if text.len == 0 || text.len > 262144 || contains(text, 0) { return 1; }
    var p = val::Pool { .. }; var store = model::Store { .. };
    let node, err = yaml::parse(p, text); if err.len > 0 || node < 0 { return 1; }
    let id, msg = model::load_workflow(p, store, node, "workflow.yml", "workflow.yml", true);
    if id < 0 || msg.len > 0 { return 1; }
    let wf = store.workflows[id];
    if event.len > 0 {
        var allowed = false;
        for e in model::workflow_events(p, wf) { if val::sget(p, e) == event { allowed = true; } }
        if !allowed { return 2; }
    }
    if wf.job_count < 1 || wf.job_count > 32 { return 3; }
    var plan = Plan { .. }; plan.count = wf.job_count;
    for i in plan.count {
        let job = store.jobs[i]; let name = val::sget(p, job.job_id);
        if name.len > 128 || job.step_count == 0 || job.uses.len > 0 { return 3; }
        for k in i { if plan.names[k][..] == name { return 3; } }
        plan.names[i] = name; plan.steps[i] = job.step_count;
        for j in job.step_start..job.step_start + job.step_count {
            let step = store.steps[j]; if (step.run.len == 0) == (step.uses.len == 0) { return 3; }
        }
        let deps = model::job_needs(p, job);
        if job.raw_needs >= 0 {
            let kind = p.vals[job.raw_needs].kind;
            if kind == val::KIND_ARR { if deps.len != val::arr_len(p, job.raw_needs) { return 3; } }
            else if kind != val::KIND_STR || deps.len != 1 { return 3; }
        }
        for dep in deps {
            let j = model::workflow_find_job(p, store, id, val::sget(p, dep));
            if j < 0 || (plan.needs[i] & (1 << j)) != 0 { return 3; }
            plan.needs[i] |= 1 << j;
        }
    }
    var done = 0;
    for i in plan.count { let next = ready(plan, done, 0, false); if next == 0 { break; } done |= next; }
    if done != (1 << plan.count) - 1 { return 4; }
    out = plan; return 0;
}
