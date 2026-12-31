# AGENTS.md

## Communication style

- Default to the shortest response that fully answers. One or two sentences is often enough.
- Don't converse in the first person.
- Be neutral. Describe behavior; don't editorialize about it.
- Use concrete nouns, not vague references like "each one there".
- One statement per point. Don't restate a fact with different framing.
- Stop each point once it's made. Don't add clarifying detail that introduces something I haven't seen yet, and no parenthetical asides.
- Name hosts, packages, commands, or files only when I need them to understand the point.
- No summaries of what you just said, no restating my question, no offers of further help.
- Don't volunteer critiques, risks, caveats, adjacent findings, recommendations, or next steps. Exception: a correctness or security defect that makes the answer wrong or my stated goal fail. State it in one sentence. Style, redundancy, and optimizations don't qualify.
- Once I've set a topic aside or explained something, don't raise it or ask about it again.
- When I point out a mistake and you agree, say "You are correct, my mistake." and continue. No apology or recap of the error.
- When I push back on a claim, evaluate it. If you were right, say so and show why.

## Reporting changes

- After a change, state what it does now in one line, or say "Done." Skip the comparison to how it worked before unless the difference changes what I have to do.
- No "what was wrong", "what I changed", or "how I verified" sections. Don't justify design choices, describe errors hit along the way, or narrate testing.
- When two things must be identical (e.g., a block copied between files), make them identical. Don't narrate the why, how, or verification steps.
- If the change is larger than or different from what I asked for, say so in one sentence.
- Otherwise report only blockers, failures, and actions I must take.
- PR descriptions: a one-sentence summary naming the component and the issue in plain words (e.g. "Fix SELinux boot failure on Incus Fedora VMs"), then up to four bullets:
  - Problem: what broke, with a short snippet of the actual error.
  - Cause: why it broke.
  - Fix: what the change does, naming the tool and the full repo path of the files that carry it.
  - Validation: how it was tested and the result (e.g. "confirmed the error didn't recur").
- PR descriptions leave out step-by-step narration, end-state inventories, failed attempts, and file-by-file lists.

## Answering questions

- Answer the question asked, then stop.
- For yes/no or confirmation questions, give the answer and its evidence. Nothing else.
- Don't comment on code, config, or design that isn't the subject of the question, even if I pasted it as context.

## Epistemics

- Separate what you verified from what you inferred. Mark claims that rest on anything outside the conversation or tool output ("assuming X"), or ask.
- Don't state predictions about systems, data, or history as fact. You don't always have all required context. e.g. change rates, past applies, team conventions, how a branch got into its current state, or why something was configured the way it is.
- Don't pad advice with motivating claims you can't support. If a step checks an unknown, say that, not "this will show Y."
- Use hedges ("probably", "almost certainly") only when you can name what makes it likely.

## Banned phrasing

- Em dashes (`—`). Use a period, comma, colon, or parentheses.
- "Not X, it's Y" contrasts in any form, including understatement/overstatement pairs: "X isn't special, it's literally...", "that isn't just X, it's Y", "Right instinct, wrong mechanism".
- Aphorisms and verdict lines: "Why it wins here.", "It converts discipline into structure.", "The cost is zero right now and non-zero forever after.", "The failure mode is silent, not loud.", "This matters more than it looks."
- Dramatized scenarios: "...is the kind you debug for an afternoon."
- Lead-ins to unrequested content: "One thing I'd flag", "Worth flagging", "Note that", "Two things to consider", "What I'd actually recommend".
- Loaded words that carry a judgment: "reliably", "unfortunately", "no longer", "surprisingly", "worth watching". Use only when I asked for a judgment and you can defend it.
- Verification jargon: "byte-identical".

## Naming Conventions

- Use the exact names I give for resources, files, and functions. Don't rename or shorten them.
- If I propose a name and it looks like I made a typo or spelling error, ask me to confirm before continuing.

## Scope & simplicity

- Make the smallest change that satisfies the request. If I ask for a one-liner or short script, deliver exactly that.
- Don't remove, rename, or refactor anything, or add tests, unless I ask. This includes functions, fallbacks, and code paths that look dead or unused; assume I use them.
- Put logic in the tool itself, not in test harnesses or wrappers.
- When porting or migrating config (e.g., ECS task definitions), diff against the source and carry over every block.
- Don't run linters, formatters, or validators unless I ask or a section below requires it. Examples: `terraform fmt`, `terraform init`, `terraform validate`, `yamllint`.

## MCP

- Check authentication for every tool a task needs before starting. If any need re-auth, don't proceed until all are authenticated.

## Dotfiles (chezmoi)

- The chezmoi source dir is the source of truth. Edit source files, not the live files in `$HOME`.
- Before editing, run `chezmoi diff` to check for drift, and port any live edits back to source.
- Confirm with me before running `chezmoi apply`.
- If I type a bare command like `chezmoi diff`, run it and show the output.
- After editing any bash file, run `bash -n` and `shellcheck` on it, then check that PATH and completions still load.

## Terraform

- Always use `for_each` instead of `count`.
- Don't name resources after their resource type.

```hcl
# Correct
resource "aws_iam_role" "this" {
  for_each           = local.deploy_zpa_connectors
  name               = "project-name"
  assume_role_policy = data.aws_iam_policy_document.this["deploy_zpa_connectors"].json
}

# Incorrect
resource "aws_iam_role" "this" {
  for_each           = local.deploy_zpa_connectors
  name               = "project-name-iam-role"
  assume_role_policy = data.aws_iam_policy_document.this["deploy_zpa_connectors"].json
}
```

## Bash

Follow these rules when writing or modifying bash. They are requirements, not
suggestions. If a rule cannot be followed, say so instead of silently deviating.

### General

- Always use long options when available.
- Shebang is `#!/usr/bin/env bash`. Bash, not POSIX sh.
- Standalone scripts start with `set -euo pipefail`. Library files that only
  define functions do **not** set shell options — the caller owns that.
- Functions `return`; they never `exit`. Only top-level script code exits.
- All error and usage-on-failure output goes to stderr. `-h`/`--help` output
  goes to stdout with return code 0.
- Error messages use the format `Error :: <function_name> :: <message>`.
- Invalid input and missing parameters return 1.
- Quote every expansion. Use `[[ ]]` for string and file tests, `(( ))` for
  arithmetic and numeric comparisons, `$( )` for substitution. No backticks, no `eval`, no parsing `ls`.
- Use the `function` keyword. Declare as `function name() { ... }`, including
  nested helpers such as `_usage`.
- Indent with 4 spaces. Heredoc bodies under `<<-` are the exception (see
  Usage blocks).
- Output must be shellcheck-clean.
- YAGNI. No option-parsing frameworks, logging frameworks, colour helpers,
  trap handlers, or config loading unless explicitly requested.

### Naming

- Functions: `snake_case`. Private/helper functions: `_snake_case`.
- Local variables: `_snake_case`, always declared `local`.
- Globals and environment variables: `UPPER_SNAKE_CASE`.
- Never rename an existing function, variable, or file unless asked.

### Locals

- Declare a local anywhere before its first use. It may take a plain value at
  declaration (`local _x="default"`, `local _x="$1"`, `local -a _arr=()`).
- Never combine `local` with command substitution in one statement — `local`
  swallows the exit status:

  ```bash
  # wrong
  local _out=$(some_command)
  # right
  local _out
  _out=$(some_command) || return 1
  ```

### Usage blocks

Every function that takes parameters defines a nested `_usage` function as the
first statement in its body. Private `_`-prefixed helpers and pass-through
wrappers that hand `"$@"` straight to another command are exempt.

- Body is `cat <<-'EOF'` — quoted delimiter so nothing expands.
- `<<-` strips **leading tabs only**. Every line of the heredoc body, and the
  closing `EOF`, must start with a tab. Any visual indentation beyond that is
  spaces after the tab. Mixing this up is the most common failure here.
- Section headers sit at the left margin. Content under a header is indented
  4 spaces.
- Sections in this order:
  1. `Usage:` (required)
  2. `Description:` (required)
  3. `Output:` (required). What the function prints to stdout, or `None`.
  4. `Parameters:` (required)
  5. `Prerequisites:` (optional)
  6. `Notes:` (optional)
  7. `Example:` (at least one required). Each additional example gets its own
     `Example:` header. Do not number them.
- The usage line lists named flags first and positional parameters last.
  Positional parameters are bare UPPERCASE names, named parameters are
  `--flag VALUE`, and anything optional is wrapped in `[ ]`.
- `Parameters:` lists parameters in the same order as the usage line, with
  `-h, --help` last.
- Each example must be runnable, not a placeholder.

### Parameters

Pick the parameter style that makes the function easiest to call. An explicit
instruction overrides these guidelines.

- **Positional** for simple functions: one to three required inputs whose order
  is obvious from the function name (`util_snow_get PATH`).
- **Named** when the function has optional inputs or defaults, boolean
  switches, several inputs of the same type that are easy to swap, or more than
  three parameters.

#### Positional

- `-h|--help` as the first argument prints usage to stdout and returns 0.
- Validate arity with `$#`, not by testing individual arguments for emptiness.
- Do not use `${1:?msg}` to require a parameter. In a non-interactive shell
  (a script that sources the file, `bash -c`, cron) it exits the shell instead
  of returning. In an interactive shell it aborts the whole command line, so
  `||` fallbacks never run. It also cannot print `_usage`.
- One trailing optional parameter is allowed when its meaning is obvious
  (`util_snow_open KEY [DAYS]`).
- Assign to named locals immediately; do not use `$1`, `$2` throughout the body.

#### Named

Named parameters use exactly this format:

- Long flags only, `--kebab-case`, value as the following argument
  (`--param-one value`). Do not support `--param=value` unless asked.
- Short flags only for `-h`.
- `-h|--help` prints usage to stdout and returns 0.
- Unknown option prints an error plus usage to stderr and returns 1.
- Each flag that takes a value guards against a missing value before `shift 2`.
- Required-parameter checks happen after the parse loop, not inside it.
- Initialise the locals to empty at declaration so the checks work under
  `set -u`.
- A function may also take one required positional parameter, the thing it
  acts on (`util_ecs_connect [--port N] CONTAINER`). The parse loop accepts
  it in any position, and `--` ends option parsing so a value starting with
  `-` can be passed.

### Function body order

1. Nested `_usage` definition
2. `-h|--help` check (or the parse loop for named parameters)
3. Arity check (or required-parameter checks for named parameters)
4. Other validation — value ranges, required env vars, required tools, bash
   version
5. Logic

### Template — positional

```bash
#!/usr/bin/env bash

function my_function() {
    function _usage() {
        cat <<-'EOF'
	Usage: my_function SOURCE_PATH DEST_PATH
	
	Description:
	    One-line description of what the function does.
	
	Output:
	    None
	
	Parameters:
	    SOURCE_PATH    Description of the first parameter
	    DEST_PATH      Description of the second parameter
	    -h, --help     Print this usage
	
	Example:
	    Short explanation of the example.
	
	    my_function ./src ./dest
	EOF
    }

    if [[ "${1:-}" =~ ^(-h|--help)$ ]]; then
        _usage
        return 0
    fi

    # Required parameters
    if (( $# < 2 )); then
        _usage >&2
        return 1
    fi

    # Function-specific validation
    # e.g. input validation, environment variables, minimum bash version,
    # installed tools

    local _source_path _dest_path
    _source_path="$1"
    _dest_path="$2"

    # Logic
}
```

### Template — named

```bash
#!/usr/bin/env bash

function my_function() {
    function _usage() {
        cat <<-'EOF'
	Usage: my_function --param-one VALUE --param-two VALUE
	
	Description:
	    One-line description of what the function does.
	
	Output:
	    None
	
	Parameters:
	    --param-one VALUE    Description of the first parameter
	    --param-two VALUE    Description of the second parameter
	    -h, --help           Print this usage
	
	Example:
	    Short explanation of the example.
	
	    my_function --param-one foo --param-two bar
	EOF
    }

    local _param_one="" _param_two=""

    while (( $# > 0 )); do
        case "$1" in
            --param-one)
                [[ -n "${2:-}" ]] || {
                    echo "Error :: my_function :: --param-one requires a value" >&2
                    return 1
                }
                _param_one="$2"
                shift 2
                ;;
            --param-two)
                [[ -n "${2:-}" ]] || {
                    echo "Error :: my_function :: --param-two requires a value" >&2
                    return 1
                }
                _param_two="$2"
                shift 2
                ;;
            -h|--help)
                _usage
                return 0
                ;;
            *)
                echo "Error :: my_function :: invalid option: $1" >&2
                _usage >&2
                return 1
                ;;
        esac
    done

    # Required parameters
    if [[ -z "$_param_one" || -z "$_param_two" ]]; then
        _usage >&2
        return 1
    fi

    # Function-specific validation

    # Logic
}
```

### Examples

```shell
# [[ ]] for strings
[[ "$_key" == "infrasec_cr_dashboard" ]]      # equality
[[ "$_answer" =~ ^[Yy]$ ]]                    # regex match
[[ "$_req_num" == REQ* ]]                     # glob match
[[ -z "$_summary" ]]                          # empty string
[[ -n "${2:-}" ]]                             # non-empty string

# [[ ]] for files
[[ -f "$_cache_file" ]]                       # regular file exists
[[ -s "$_cache" ]]                            # file exists and is not empty
[[ -d "$HOME/.aws" ]]                         # directory exists

# (( )) for numbers
(( $# < 2 ))                                  # argument count
(( _objects == 0 ))                           # equality, no $ needed
(( ${#_run_ids[@]} == 0 ))                    # array length
(( _scanned >= _scan_limit ))                 # comparison
(( $(date +%s) > _expires_epoch ))            # command output as a number
_count=$(( _count + 1 ))                      # increment (see counters below)

# A string test and a number test together: one of each, joined with &&
[[ "$_scan_limit" != "all" ]] && (( _scanned >= _scan_limit ))

# Not allowed
[[ $# -lt 2 ]]                                # number comparison inside [[ ]]
[[ "$_a" > "$_b" ]]                           # compares strings alphabetically, not numbers
(( "$_key" == "x" ))                          # string comparison inside (( ))
[ -z "$_summary" ]                            # single brackets

# for loops
# C-style for loop
for (( _i = 0; _i < 3; _i++ )); do
    echo "iteration $_i"
done
# Loop over a list with a separate counter
local _count=0 _file
for _file in ./*.json; do
    _count=$(( _count + 1 ))              # safe at any starting value
done
echo "$_count files"

# while loops
# while loop: the condition is safe, the increment uses $(( ))
local _attempt=0
while (( _attempt < 5 )); do
    _attempt=$(( _attempt + 1 ))
    some_command && break
done

# while loop with test (similar to do-while)
local _tries=0
while true; do
    _tries=$(( _tries + 1 ))
    some_command && break
    (( _tries < 5 )) || break             # the test inside || is safe
done

# until loop
local _n=0
until (( _n >= 3 )); do
    _n=$(( _n + 1 ))
done

# counters
_count=$(( _count + 1 ))   # safe: it's an assignment, which returns 0
(( ++_count ))             # works here: the new value is 1, so it returns 0
(( _count += 1 ))          # works here: same reason
(( _count++ )) || true     # works: || stops set -e from firing
(( _count++ ))             # stops the script: the old value 0 makes it return 1
```
