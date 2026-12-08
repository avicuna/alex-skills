# Bash-command check for protect-laws.sh: prints why a command writes to a law
# or protected hook/config file, or nothing when safe.
import os, re, shlex, sys

PROTECTED = re.compile(
    r"(^|[/\s'\"=(])(tests/laws(/|$)|LAWS\.bend$"
    r"|\.claude/(hooks(/|$)|settings(\.local)?\.json$)"
    r"|\.codex/(hooks\.json|config\.toml)$"
    r"|\.cursor/hooks(\.json$|/|$)"
    r"|[Dd]ev/alex-skills/(claude-hooks|hooks)(/|$))"
)
WRITERS = {"rm", "mv", "cp", "tee", "truncate", "ln", "unlink", "chmod", "chflags", "install", "dd", "patch"}
GIT_WRITERS = {"checkout", "restore", "rm", "mv", "apply", "stash", "clean", "reset"}
PREFIXES = {"sudo", "env", "command", "nohup", "time", "nice", "exec"}
SHELLS = {"sh", "bash", "zsh", "dash"}
INTERPRETERS = {"python", "python3", "node", "bun", "deno", "ruby", "php"}
SAFE_RUNNERS = {"pytest", "vitest", "jest", "ruff", "mypy", "bend"}


def risky(word):
    return bool(PROTECTED.search(word)) or "$" in word or "`" in word


def extract_heredocs_and_strip(text):
    out, bodies, cur, end = [], [], [], None
    for line in text.split("\n"):
        if end is not None:
            if line.strip() == end:
                bodies.append("\n".join(cur))
                cur, end = [], None
            else:
                cur.append(line)
            continue
        out.append(line)
        m = re.search(r"(?<!<)<<(?!<)-?\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\1", line)
        if m:
            end = m.group(2)
    if cur:
        bodies.append("\n".join(cur))
    return "\n".join(out), "\n".join(bodies)


def segments(text):
    lex = shlex.shlex(text.replace("\n", ";"), posix=True, punctuation_chars=";&|<>()")
    lex.whitespace_split = True
    seg, targets, has_stdin_redir = [], [], False
    toks = list(lex)
    i = 0
    while i < len(toks):
        t = toks[i]
        if t and set(t) <= set(";&|<>()"):
            if ">" in t and i + 1 < len(toks):
                targets.append(toks[i + 1])
                i += 2
                continue
            if "<" in t:
                has_stdin_redir = True
                i += 2
                continue
            yield seg, targets, has_stdin_redir
            seg, targets, has_stdin_redir = [], [], False
        else:
            seg.append(t)
        i += 1
    yield seg, targets, has_stdin_redir


def operands(args, takes_value=()):
    out, i = [], 0
    while i < len(args):
        a = args[i]
        if a in takes_value:
            i += 2
            continue
        if not a.startswith("-") or a == "-":
            out.append(a)
        i += 1
    return out


def is_interpreter_name(name):
    return name in INTERPRETERS or bool(re.match(r"^python3?\.\d+$", name))


def check(raw_text):
    stripped, heredoc_body = extract_heredocs_and_strip(raw_text)
    heredoc_mentions_protected = bool(PROTECTED.search(heredoc_body))
    in_protected_dir = False

    for words, targets, has_stdin_redir in segments(stripped):
        if any(risky(t) for t in targets):
            return "the command writes to a protected law or hook path"
        words = [w.lstrip("`") for w in words if w.lstrip("`")]
        while words and (re.match(r"^\w+=", words[0]) or os.path.basename(words[0]) in PREFIXES):
            words = words[1:]
        if not words:
            continue
        name, args = os.path.basename(words[0]), words[1:]

        # Unwrap `uv run [--flags] <tool> ...`
        if name == "uv" and args and args[0] == "run":
            rest = operands(args[1:], takes_value=("--python", "-p", "--with", "--directory"))
            if rest:
                name, args = os.path.basename(rest[0]), rest[1:]

        if name in SAFE_RUNNERS:
            continue
        if name in ("cd", "pushd"):
            in_protected_dir = any(risky(a) for a in args)
            continue
        if name in SHELLS and "-c" in args:
            i = args.index("-c")
            if i + 1 < len(args):
                why = check(args[i + 1])
                if why:
                    return why
            continue
        if is_interpreter_name(name):
            # Inline code (-c / -e) or heredoc/stdin script touching a protected path can write arbitrarily.
            if any(a in ("-c", "-e", "-") for a in args) or has_stdin_redir or not operands(args):
                if in_protected_dir or heredoc_mentions_protected or any(PROTECTED.search(a) for a in args):
                    return f"{name} inline/heredoc script references a protected law or hook path"
            # `python -m pytest ...` is a test run, not a file writer.
            if len(args) >= 2 and args[0] == "-m" and args[1] in SAFE_RUNNERS:
                continue
        if name == "xargs":
            if any(
                os.path.basename(a) in WRITERS | {"sed", "perl"} or is_interpreter_name(os.path.basename(a))
                for a in args
            ):
                return "the command pipes paths into a file-changing command"
            continue
        files = None
        if name in ("cp", "ln", "install"):
            files = operands(args)[-1:]
        elif name in WRITERS:
            files = operands(args)
        elif name == "sed" and any(
            a == "-i" or a.startswith(("-i", "--in-place")) or re.match(r"^-[a-zA-Z]*i", a) for a in args
        ):
            rest, i, script_given = [], 0, False
            while i < len(args):
                a = args[i]
                if a in ("-e", "-f"):
                    script_given, i = True, i + 2
                    continue
                if a == "-i" and i + 1 < len(args) and (args[i + 1] == "" or args[i + 1].startswith(".")):
                    i += 2
                    continue
                if not a.startswith("-"):
                    rest.append(a)
                i += 1
            files = rest if script_given else rest[1:]
        elif name == "perl" and any(re.match(r"^-[a-zA-Z]*i", a) for a in args):
            script_given = any(a in ("-e", "-E") for a in args)
            rest = operands(args, takes_value=("-e", "-E"))
            files = rest if script_given else rest[1:]
        elif name == "git":
            rest = operands(args, takes_value=("-C", "-c"))
            if rest and rest[0] in GIT_WRITERS:
                files = rest[1:] or ["$whole-tree"]
        elif name == "find" and any(a in ("-delete", "-exec", "-execdir", "-ok") for a in args):
            files = args
        if files is not None and (in_protected_dir or any(risky(f) for f in files)):
            return "the command may change a protected law or hook file"
    return ""


try:
    print(check(sys.stdin.read()))
except ValueError:
    print("the command could not be parsed")
