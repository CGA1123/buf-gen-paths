# `buf-gen-paths`

A sample repository to reproduce some differences in behaviour when using `buf
generate` with a `paths` filters across different input types for the same
underlying input module.

`buf generate` behaves ~slightly differently in how it filters the input for
generation based on how the module is being presented to the CLI, based on
[`imageCameFromAWorkspace`](https://github.com/bufbuild/buf/blob/b9efb2ced4f591ddd68196d3e13f69e1c5f900ce/private/buf/bufctl/controller.go#L1448).

This is related to discussion under https://github.com/bufbuild/buf/pull/4501
