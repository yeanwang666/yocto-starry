require recipes-devtools/rust/rust-source.inc
require recipes-devtools/rust/rust-snapshot.inc
require cargo.inc

# StarryOS: use git for patching to avoid quilt-native dependency
PATCHTOOL = "git"

