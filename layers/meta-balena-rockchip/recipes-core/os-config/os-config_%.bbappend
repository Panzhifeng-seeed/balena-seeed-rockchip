# os-config's cargo resolves the fatrw git dependency during do_compile.
# Two problems hit here: bitbake's task network isolation blocks the
# fetch, and cargo's libgit2 SSH transport dies at the banner (the
# gitconfig insteadOf rewrite turns the https dep URL into ssh).  Allow
# network and make cargo use the git CLI, whose SSH path works.
do_compile[network] = "1"
export CARGO_NET_GIT_FETCH_WITH_CLI = "true"
