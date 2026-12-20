"""lldb startup hook: auto-load LLVM's data formatters.

Walks upward from cwd looking for a recognizable llvm-project checkout and
imports the formatter script. Stops at the first `.git` root so we don't
wander off into a parent directory that happens to have the path.
"""

import os


_FORMATTER = "llvm/utils/lldbDataFormatters.py"


def __lldb_init_module(debugger, internal_dict):
    d = os.getcwd()
    while d != "/":
        p = os.path.join(d, _FORMATTER)
        if os.path.isfile(p):
            print(f"[lldbinit] loading {p}")
            debugger.HandleCommand(f"command script import {p}")
            return
        if os.path.isdir(os.path.join(d, ".git")):
            return
        d = os.path.dirname(d)
