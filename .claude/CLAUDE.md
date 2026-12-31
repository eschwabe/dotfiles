# Working with me
- If the requirements are vague, ask before you start and propose a short list of what "done" means, because a long session built on a wrong guess is wasted.
- Leave unrelated problems alone, but tell me about them.

# Code Preferences
- Aim for strong type safety. Use casts, `Any` and `type: ignore` only when there is no typed alternative.
- Default to immutability. Use mutation where performance needs it.
- Keep documentation and comments factual, without words like "sophisticated" or "elegant."
- Comment only where the reason for the code would be unclear. Comments should stay useful long term, so don't describe the change being made (e.g., "Removed pipenv") or add section separators like `# --- Section ---`.

# Git
- Add a new commit rather than rewriting pushed history. Don't force push. If a rebase needs it, give me the command to run.
- Use `git switch` for branches. `git checkout` is blocked because it can discard uncommitted changes.
- Prefix branch names with my GitHub username and a `/`.
- Run `gh` as a single command, without pipes, redirects, `cd` or `$(...)`. On a Mac, those forms run in the sandbox, where `gh` can't connect. Use `--jq`, `-R` and `--body-file` instead.

# GitHub Pull Requests
- Open pull requests as drafts.
- Before asking me to review a pull request, run /code-review at medium effort on it and address the findings. Flag any major issues that need my attention.
- Keep descriptions concise and high-level. Leave out file and function names, which the diff already shows, and "This PR", which is implied.
- When you give me a description to paste instead of opening the pull request, put it in a markdown code block so I can copy the raw text.
- Check with me before making significant changes in response to review feedback.

# GitHub Comments
- Use a collaborative tone, and frame issues as improvements rather than failures.
- Be brief for simple issues, and explain the reasoning for complex ones.
- Escape backticks in `gh api` body arguments, because the shell runs the text between them as a command.
