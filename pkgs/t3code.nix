# Provider CLIs and gh come from the agent's own PATH instead.
{ t3code }:
t3code.override {
  enableCodex = false;
  enableGitHub = false;
}
