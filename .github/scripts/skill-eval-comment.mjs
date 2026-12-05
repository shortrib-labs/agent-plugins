// Render the skill eval PR comment (.github/workflows/skill-eval.yml) from the
// eval results one workflow run collected. Each run posts a new comment on the PR: a score summary an agent
// can act on (each variant's mean score, the lift of the skill over the
// baseline, and the change since the previous push), with a link to each
// plugin's `skill-eval-report-*` artifact, which holds the full
// `tessl eval view --json` report for each eval run.
//
// The previous pushes' scores ride along in a hidden history block, so the
// next run can say whether the latest change moved the scores without reading
// anything but the latest earlier comment.

import { readdirSync, readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';

export const MARKER = '<!-- tessl-skill-eval -->';
const HISTORY_PREFIX = '<!-- tessl-skill-eval-history:';
const HISTORY_SUFFIX = ' -->';
// GitHub rejects a comment body over 65,536 characters; keep headroom.
export const MAX_BODY_CHARS = 64000;
const MAX_HISTORY_ENTRIES = 10;
// Skipped plugins named in the comment; the rest are counted. Bounds the body
// whatever the number of changed plugins.
const MAX_SKIPPED_NAMED = 20;
const BASELINE = 'baseline';

function mean(values) {
  if (values.length === 0) return null;
  return values.reduce((sum, value) => sum + value, 0) / values.length;
}

function round(value) {
  return value === null ? null : Math.round(value * 10) / 10;
}

/** Mean score per variant, overall and per scenario, from an eval view report. */
export function summarizeView(view) {
  const attributes = view?.data?.attributes ?? {};
  const scenarios = (attributes.scenarios ?? []).map((scenario) => {
    const variants = {};
    for (const solution of scenario.solutions ?? []) {
      const scores = (solution.runs ?? [])
        .map((run) => run.score)
        .filter((score) => typeof score === 'number');
      (variants[solution.variant] ??= []).push(...scores);
    }
    return {
      name: scenario.shortDescription || scenario.path || scenario.id,
      variants: Object.fromEntries(
        Object.entries(variants).map(([label, scores]) => [label, round(mean(scores))]),
      ),
    };
  });
  const labels = [...new Set(scenarios.flatMap((s) => Object.keys(s.variants)))];
  const overall = Object.fromEntries(
    labels.map((label) => [
      label,
      round(mean(scenarios.map((s) => s.variants[label]).filter((v) => typeof v === 'number'))),
    ]),
  );
  return { status: view?.status ?? attributes.status ?? 'unknown', overall, scenarios };
}

// Lift of each variant over the baseline, over only the scenarios both scored,
// so a scenario one side has no score for cannot pass as an improvement.
function lift(scenarios) {
  const labels = [...new Set(scenarios.flatMap((s) => Object.keys(s.variants)))];
  return Object.fromEntries(
    labels
      .filter((label) => label !== BASELINE)
      .map((label) => {
        const paired = scenarios.filter(
          (s) => typeof s.variants[label] === 'number' && typeof s.variants[BASELINE] === 'number',
        );
        if (paired.length === 0) return [label, null];
        return [label, round(mean(paired.map((s) => s.variants[label] - s.variants[BASELINE])))];
      }),
  );
}

function signed(value) {
  if (value === null || value === undefined) return 'n/a';
  return `${value > 0 ? '+' : ''}${value}`;
}

function percent(value) {
  return typeof value === 'number' ? `${value}%` : 'n/a';
}

/**
 * The latest earlier eval comment, whose body carries the history the next one
 * continues. Only a comment the workflow's bot authored counts: matching on
 * the marker alone would let any participant plant the marker and feed in a
 * fake history. Comments arrive oldest first, as the API lists them.
 */
export function findPreviousComment(comments) {
  return comments.findLast(
    (comment) => comment.user?.login === 'github-actions[bot]' && comment.body?.startsWith(MARKER),
  );
}

export function parseHistory(body) {
  if (!body) return [];
  const start = body.indexOf(HISTORY_PREFIX);
  if (start === -1) return [];
  const end = body.indexOf(HISTORY_SUFFIX, start + HISTORY_PREFIX.length);
  if (end === -1) return [];
  try {
    const encoded = body.slice(start + HISTORY_PREFIX.length, end).trim();
    const history = JSON.parse(Buffer.from(encoded, 'base64').toString('utf8'));
    return Array.isArray(history) ? history : [];
  } catch {
    return [];
  }
}

function renderHistory(history) {
  const encoded = Buffer.from(JSON.stringify(history), 'utf8').toString('base64');
  return `${HISTORY_PREFIX}${encoded}${HISTORY_SUFFIX}`;
}

/**
 * Read the results directory the eval jobs uploaded: one subdirectory per
 * plugin holding meta.json ({plugin_dir, outcome}), the `tessl eval run --json`
 * output as run.json, and one view-<eval run id>.json per eval run. Each
 * subdirectory is named after the artifact it was downloaded from.
 */
export function readResults(resultsDir) {
  if (!existsSync(resultsDir)) return [];
  return readdirSync(resultsDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => ({ artifactName: entry.name, dir: join(resultsDir, entry.name) }))
    .filter(({ dir }) => existsSync(join(dir, 'meta.json')))
    .map(({ artifactName, dir }) => {
      const meta = JSON.parse(readFileSync(join(dir, 'meta.json'), 'utf8'));
      const views = readdirSync(dir)
        .filter((name) => /^view-.+\.json$/.test(name))
        .sort()
        .flatMap((name) => {
          try {
            return [{ id: name.slice(5, -5), report: JSON.parse(readFileSync(join(dir, name), 'utf8')) }];
          } catch {
            return [];
          }
        });
      return { pluginDir: meta.plugin_dir, outcome: meta.outcome, artifactName, views };
    })
    .sort((a, b) => a.pluginDir.localeCompare(b.pluginDir));
}

function renderPluginSummary(result, previous, { scenarioRows = true } = {}) {
  const lines = [`### \`${result.pluginDir}\``, ''];
  if (result.artifactUrl) lines.push(`Full report: [\`${result.artifactName}\`](${result.artifactUrl})`, '');
  if (result.views.length === 0) {
    lines.push(`The eval did not produce a report (outcome: ${result.outcome || 'unknown'}). See the workflow run.`, '');
    return { lines, scores: null };
  }
  let scores = null;
  for (const { id, report } of result.views) {
    const summary = summarizeView(report);
    scores ??= summary.overall;
    const variantLabels = Object.keys(summary.overall);
    const lifts = lift(summary.scenarios);
    lines.push(`Eval run \`${id}\`: **${summary.status}**`);
    lines.push('');
    lines.push('| Variant | Mean score | Lift over baseline | Change since previous push |');
    lines.push('| --- | ---: | ---: | ---: |');
    for (const label of variantLabels) {
      const before = previous?.[label];
      const now = summary.overall[label];
      const change = typeof before === 'number' && typeof now === 'number' ? signed(round(now - before)) : 'n/a';
      lines.push(`| ${label} | ${percent(now)} | ${label === BASELINE ? '' : signed(lifts[label])} | ${change} |`);
    }
    lines.push('');
    if (scenarioRows && summary.scenarios.length > 0) {
      lines.push('| Scenario | ' + variantLabels.join(' | ') + ' |');
      lines.push('| --- | ' + variantLabels.map(() => '---:').join(' | ') + ' |');
      for (const scenario of summary.scenarios) {
        const name = String(scenario.name).replaceAll('|', '\\|').replaceAll('\n', ' ');
        lines.push(`| ${name} | ${variantLabels.map((label) => percent(scenario.variants[label])).join(' | ')} |`);
      }
      lines.push('');
    }
  }
  return { lines, scores };
}

/**
 * Build the comment body: the score summary, with a link to each plugin's
 * artifact for the full report. The whole body stays within MAX_BODY_CHARS:
 * the per-scenario tables are left out first, then the oldest history.
 *
 * @param {object} input
 * @param {Array} input.results what readResults returned
 * @param {string} input.headSha the PR head commit the evals ran on
 * @param {string} input.runUrl the workflow run, which holds the full reports as artifacts
 * @param {Record<string, string>} [input.artifactUrls] download URL of each artifact, by name
 * @param {string[]} [input.selected] plugin directories the run set out to evaluate
 * @param {string[]} [input.skipped] plugin directories over the per-run cap
 * @param {string} [input.previousBody] the body of the latest earlier eval comment
 */
export function renderComment({ results, headSha, runUrl, artifactUrls = {}, selected = [], skipped = [], previousBody = '' }) {
  const shortSha = headSha.slice(0, 12);
  // A rerun of an evaluated commit replaces that commit's entry in place and
  // still compares with the push before it, so history stays in push order.
  const history = parseHistory(previousBody);
  const rerunIndex = history.findIndex((entry) => entry?.sha === shortSha);
  const previousEntry = rerunIndex === -1 ? history.at(-1) : history[rerunIndex - 1];

  // A selected plugin whose job left no result (a failed setup step, a lost
  // upload) is still named, so it cannot drop out of the comment unnoticed.
  const collected = new Set(results.map((result) => result.pluginDir));
  const allResults = [
    ...results.map((result) => ({ ...result, artifactUrl: artifactUrls[result.artifactName] })),
    ...selected
      .filter((dir) => !collected.has(dir))
      .map((dir) => ({ pluginDir: dir, outcome: 'no result collected', views: [] })),
  ].sort((a, b) => a.pluginDir.localeCompare(b.pluginDir));

  const head = [
    MARKER,
    '## Skill eval report',
    '',
    `Evals for the plugins whose skills this PR changes, run on \`${shortSha}\` ([workflow run](${runUrl})). ` +
      'Each score is the mean rubric score across scenarios and repeats. A higher lift means the skill helps more ' +
      'than the baseline agent without it, measured over the scenarios both scored; compare "Change since previous push" to see whether the latest commit improved the skill. ' +
      'The full `tessl eval view --json` report for each eval run is in the plugin\'s `skill-eval-report-*` artifact.',
    '',
  ];
  if (allResults.length === 0) {
    head.push('No changed skill with eval scenarios at this commit, so no eval ran.', '');
  }
  if (skipped.length > 0) {
    const named = skipped.slice(0, MAX_SKIPPED_NAMED).map((dir) => `\`${dir}\``);
    if (skipped.length > MAX_SKIPPED_NAMED) named.push(`and ${skipped.length - MAX_SKIPPED_NAMED} more`);
    head.push(`Not evaluated, over the per-run limit: ${named.join(', ')}.`, '');
  }

  const entry = { sha: shortSha, scores: {} };
  const renderSummaries = (options) =>
    allResults
      .map((result) => {
        const { lines, scores } = renderPluginSummary(result, previousEntry?.scores?.[result.pluginDir], options);
        if (scores) entry.scores[result.pluginDir] = scores;
        return lines.join('\n');
      })
      .join('\n');
  let summaries = renderSummaries({ scenarioRows: true });
  let nextHistory = (rerunIndex === -1 ? [...history, entry] : history.with(rerunIndex, entry)).slice(-MAX_HISTORY_ENTRIES);
  const body = () => [head.join('\n'), summaries, renderHistory(nextHistory)].join('\n');

  if (body().length > MAX_BODY_CHARS) {
    summaries = renderSummaries({ scenarioRows: false }) +
      '\n\nPer-scenario tables left out to fit a comment; they are in the full reports.\n';
  }
  while (body().length > MAX_BODY_CHARS && nextHistory.length > 1) {
    nextHistory = nextHistory.slice(1);
  }
  if (body().length > MAX_BODY_CHARS) {
    summaries = `The score tables are too large for a comment; they are in the full reports in the [workflow run](${runUrl}).\n`;
  }
  return body();
}

