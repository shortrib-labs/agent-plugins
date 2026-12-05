#!/usr/bin/env node
// Requires a skill eval report for every plugin whose skills a pull request
// changes, so the required `skill-eval-gate` job in plugin-validation.yml can block a merge
// that would land a skill change no eval ran on. It lists the plugins with
// changed skills and eval scenarios (list-changed-skill-plugins.sh), waits for
// the newest Skill eval workflow run on the pull request head, and passes only
// when each of those plugins has an `Eval <plugin dir>` job that succeeded. The
// eval job succeeds only when it produced a report, whatever the score, so a
// failed, timed-out, cancelled or missing eval fails the gate. A pull request
// that changes no such skill passes at once.
//
// Environment:
//   REPO          owner/name of the repository
//   HEAD_REPO     owner/name of the repository the pull request head is in
//   BASE_SHA      the pull request base commit
//   HEAD_SHA      the pull request head commit
//   CHECKOUT_DIR  a checkout holding the history of both commits (default .)
//   APPEAR_TIMEOUT_SECONDS  how long to wait for the eval run to exist (default 600)
//   TIMEOUT_SECONDS         how long to wait for it to complete (default 8400)
//   POLL_SECONDS            seconds between reads (default 30, at least 1)

import { execFileSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';

export const WORKFLOW_FILE = 'skill-eval.yml';

/** The eval job's name in skill-eval.yml is this prefix and the plugin dir. */
export const EVAL_JOB_PREFIX = 'Eval ';

const RERUN_HINT =
  'Re-run the failed Skill eval jobs; this job re-runs when the Skill eval workflow completes.';

/**
 * What the gate does with the plugins that need a report and the newest Skill
 * eval run on the head (or its absence): wait, pass, or fail with a message.
 */
export function decide({ pluginDirs, fork, run, jobs, elapsedSeconds, appearTimeoutSeconds, timeoutSeconds }) {
  if (pluginDirs.length === 0) {
    return { kind: 'pass', message: 'No changed skill in a plugin with eval scenarios; no eval report is required.' };
  }
  const named = pluginDirs.join(', ');
  if (fork) {
    return {
      kind: 'fail',
      message: `This pull request changes skills with eval scenarios (${named}), and the skill eval does not run on pull requests from forks. Push the branch to this repository and open the pull request from there.`,
    };
  }
  if (run === undefined) {
    if (elapsedSeconds >= appearTimeoutSeconds) {
      return {
        kind: 'fail',
        message: `This pull request changes skills with eval scenarios (${named}), and no Skill eval run appeared on its head within ${appearTimeoutSeconds} seconds.`,
      };
    }
    return { kind: 'wait' };
  }
  if (run.status !== 'completed') {
    if (elapsedSeconds >= timeoutSeconds) {
      return {
        kind: 'fail',
        message: `The Skill eval run did not complete within ${timeoutSeconds} seconds: ${run.html_url}. This job re-runs when it completes.`,
      };
    }
    return { kind: 'wait' };
  }
  const problems = pluginDirs.flatMap((dir) => {
    const job = jobs.find((candidate) => candidate.name === `${EVAL_JOB_PREFIX}${dir}`);
    if (job === undefined) return [`${dir} was not evaluated`];
    if (job.conclusion !== 'success') return [`${dir} produced no report (eval job ${job.conclusion}): ${job.html_url}`];
    return [];
  });
  if (problems.length > 0) {
    return {
      kind: 'fail',
      message: `The skill eval must produce a report for every changed plugin with eval scenarios: ${problems.join('; ')}. ${RERUN_HINT} Run: ${run.html_url}`,
    };
  }
  return { kind: 'pass', message: `The skill eval produced a report for ${named}: ${run.html_url}` };
}

/** The newest Skill eval run triggered by a pull request on the commit. */
export function newestRun(runs) {
  return runs
    .filter((run) => run.event === 'pull_request')
    .sort((left, right) => right.id - left.id)[0];
}

/** Consecutive failed reads before the gate gives up. */
const MAX_READ_FAILURES = 5;

/** Longest a single GitHub API read may take before it counts as failed. */
const READ_TIMEOUT_MS = 60_000;

function ghApi(path) {
  return JSON.parse(
    execFileSync('gh', ['api', path], { encoding: 'utf8', timeout: READ_TIMEOUT_MS }),
  );
}

function readRuns(repo, headSha) {
  return ghApi(
    `repos/${repo}/actions/workflows/${WORKFLOW_FILE}/runs?head_sha=${headSha}&event=pull_request&per_page=100`,
  ).workflow_runs;
}

function readJobs(repo, runId) {
  return ghApi(`repos/${repo}/actions/runs/${runId}/jobs?filter=latest&per_page=100`).jobs;
}

function listChangedPlugins(checkoutDir, baseSha, headSha) {
  const script = fileURLToPath(new URL('./list-changed-skill-plugins.sh', import.meta.url));
  const output = execFileSync('bash', [script, baseSha, headSha], {
    cwd: checkoutDir,
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'inherit'],
  });
  return JSON.parse(output).plugin_dir;
}

function seconds(name, fallback, minimum) {
  const value = Number(process.env[name] ?? fallback);
  if (!Number.isFinite(value) || value < minimum) {
    throw new Error(`${name} must be at least ${minimum} seconds`);
  }
  return value;
}

async function main() {
  const { REPO: repo, HEAD_REPO: headRepo, BASE_SHA: baseSha, HEAD_SHA: headSha } = process.env;
  if (!repo || !headRepo || !baseSha || !headSha) {
    throw new Error('REPO, HEAD_REPO, BASE_SHA and HEAD_SHA are required');
  }
  const appearTimeoutSeconds = seconds('APPEAR_TIMEOUT_SECONDS', 600, 0);
  const timeoutSeconds = seconds('TIMEOUT_SECONDS', 8400, 0);
  const pollSeconds = seconds('POLL_SECONDS', 30, 1);
  const pluginDirs = listChangedPlugins(process.env.CHECKOUT_DIR || '.', baseSha, headSha);
  const fork = headRepo !== repo;
  const started = Date.now();
  let readFailures = 0;
  for (;;) {
    let run;
    let jobs = [];
    if (pluginDirs.length > 0 && !fork) {
      try {
        run = newestRun(readRuns(repo, headSha));
        if (run?.status === 'completed') jobs = readJobs(repo, run.id);
        readFailures = 0;
      } catch (error) {
        readFailures += 1;
        if (readFailures >= MAX_READ_FAILURES) {
          console.log(
            `::error::Could not read the Skill eval run ${MAX_READ_FAILURES} times in a row: ${error.message}. Re-run this job.`,
          );
          process.exitCode = 1;
          return;
        }
        console.log(`Could not read the Skill eval run, retrying: ${error.message}`);
        await new Promise((resolve) => setTimeout(resolve, pollSeconds * 1000));
        continue;
      }
    }
    const decision = decide({
      pluginDirs,
      fork,
      run,
      jobs,
      elapsedSeconds: (Date.now() - started) / 1000,
      appearTimeoutSeconds,
      timeoutSeconds,
    });
    if (decision.kind === 'pass') {
      console.log(decision.message);
      return;
    }
    if (decision.kind === 'fail') {
      console.log(`::error::${decision.message}`);
      process.exitCode = 1;
      return;
    }
    await new Promise((resolve) => setTimeout(resolve, pollSeconds * 1000));
  }
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  await main();
}

