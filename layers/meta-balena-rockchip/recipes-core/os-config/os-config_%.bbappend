# os-config's cargo fetches its git dependencies from github during
# do_compile; bitbake's task network isolation blocks that, so declare
# the task needs network.
do_compile[network] = "1"
