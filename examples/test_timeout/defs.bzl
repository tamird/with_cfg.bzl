load("@with_cfg.bzl", "with_cfg")

def _executable_test_impl(ctx):
    executable = ctx.actions.declare_file(ctx.label.name)
    ctx.actions.symlink(output = executable, target_file = ctx.executable.binary)
    return [DefaultInfo(
        executable = executable,
        runfiles = ctx.attr.binary[DefaultInfo].default_runfiles,
    )]

executable_test = rule(
    implementation = _executable_test_impl,
    attrs = {
        "binary": attr.label(
            cfg = "target",
            executable = True,
            mandatory = True,
        ),
    },
    test = True,
)

# A macro forces the wrapper path even when Bazel supports rule extension.
def _wrapped_test(**kwargs):
    executable_test(**kwargs)

short_timeout_test, _alias, _frontend_test = with_cfg(executable_test).set("test_timeout", "17").build()
wrapped_timeout_test, _wrapped_alias, _wrapped_frontend_test = with_cfg(_wrapped_test).set("test_timeout", "17").build()
