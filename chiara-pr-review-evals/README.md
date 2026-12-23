# chiara-pr-review: test results

Tested on 2026-12-22 against a plain prompt ("review the changes in this diff"), on four merged PRs whose real problems were already known.

**At high effort the skill found 48% of the known problems and the plain prompt found 25%. At medium effort they tied at 23%.** That is why the skill defaults to high.

![Share of known problems found, by effort and by PR](results-chart.png)

## Scores

Points found: 1 for a full find, 0.5 for a partial one.

| | Possible | Skill, medium | Plain prompt, medium | Skill, high | Plain prompt, high |
|---|---|---|---|---|---|
| PR 7434 | 24 | 5 | 6 | 9 | 6 |
| PR 7411 | 9 | 6.5 | 5.5 | 9 | 7 |
| PR 7415 | 42 | 6.5 | 6.5 | 15 | 5.5 |
| PR 7360 | 24 | 4.5 | 5 | 14.5 | 6.5 |
| **Total** | **99** | **22.5** | **23** | **47.5** | **25** |

The skill's scores by how serious the problem was:

| Severity | Possible | Skill, medium | Skill, high |
|---|---|---|---|
| High | 21 | 10.5 | 12 |
| Medium-High | 6 | 3 | 3 |
| Medium | 57 | 6 | 23.5 |
| Low-Medium and Low | 15 | 3 | 9 |

## Which effort to use

- **High (default):** payments, permissions, personal data, migrations, background jobs, imports, deploy settings, and anything large or hard to undo.
- **Medium:** docs, copy, small refactors, local-only tools, and small changes that are easy to undo. It takes about 1 minute instead of roughly 2 to 6, and lists about half as many findings (8 instead of 16).

This split is a rule of thumb. The test did not include PRs chosen for being low risk.

## How it was tested

- Each PR was reviewed as it stood before reviewers' feedback was applied.
- Each side ran 3 times per PR at each effort level, on Sonnet, with the same tools and no access to the PR's comments.
- The skill used one reviewer at medium and three at high.
- Answer keys came mostly from the comments and fixes on the original PRs.

## Limits

- Four PRs is a small sample. Differences of a point or two mean little.
- Claude did the scoring and knew which side wrote each review.
- Findings that were not in the answer keys were not scored or checked.
- High changes both the effort and the number of reviewers, so the test can't say which one helps. The plain prompt barely improved at high effort, which points to the reviewers.
- Some problems were missed by both sides at both efforts, including three High-severity ones.
- An earlier medium round is left out because most of its skill runs never launched the reviewer. It scored about the same (21.5 and 22).

## Running it again

Run these from this folder. You need `gh` and `claude` logged in, and a local clone of the repo you are testing on.

1. Copy `cases.example.txt` to `cases.txt`. Put one PR per line: its number, then the full SHA of the commit to review.
2. Create the answer keys, then check them by hand:

   ```bash
   bash answers.sh path/to/repo
   ```

3. Run the reviews. `EFFORT` can be changed, and defaults to medium here:

   ```bash
   EFFORT=high bash run.sh path/to/repo ../chiara-pr-review
   ```

4. Score each review in `results-<model>-<effort>/` against `answers/`.

`run.sh` stops if that results folder already has files, so rename the old one first.

Keep this folder outside `chiara-pr-review/`. `run.sh` copies the whole skill folder into each test, so answer keys stored there would be visible to the skill. The keys, reviews and detailed scores describe private code, so `.gitignore` keeps them out of this repo.
