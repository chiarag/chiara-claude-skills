# Rules for this repo

This repo is **public**. It holds general-purpose Claude skills. Anything committed here can be read by anyone and stays in the git history, even if it is deleted later.

## Never put these in the repo

This covers skills, docs, examples, test results, images, file names and commit messages.

- **Secrets:** passwords, API keys, tokens, private keys, cookies, connection strings or `.env` contents, including expired ones.
- **How private systems work:** auth and login flows, permission rules, security controls, architecture, database schemas, deploy setup, or internal hostnames, URLs and IDs.
- **Private code:** source, diffs, file paths, or class, function and setting names from a private codebase.
- **Problems in private code:** bugs, vulnerabilities, incidents or review findings, whether or not they are fixed.
- **People and companies:** customer or user data, coworkers' names or comments, and the names of employers, clients or their private repos.

## What is fine

- General advice that applies to any codebase, such as "check that webhook signatures are verified".
- Widely used public tools and frameworks named as examples.
- Made-up examples with obvious placeholders, such as `example.com`, `<owner>/<repo>` and `YOUR_API_KEY`.
- Test scores and totals that don't describe the code or the problems found.

## Before committing

1. Read the full staged diff, and open any images, with this list in mind.
2. If something is specific to a private system, make it general or leave it out.
3. If you are not sure, stop and ask. Say where it is and what kind of detail it is, without repeating a secret.
4. Do not use `git add -f` or loosen a `.gitignore` to get test data in.

If something sensitive was already pushed, tell the user right away. Deleting it in a new commit does not remove it, and any exposed secret needs to be replaced.
