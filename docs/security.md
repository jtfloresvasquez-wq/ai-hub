# Security

- **The RunPod port link is public.** Anyone who has it can reach the login page. Create the admin account first, use a long unique password, and turn off sign-ups.
- **Never expose Ollama's port (11434).** It has no login. The start script binds it to 127.0.0.1.
- **Safer option:** run Tailscale inside the pod in userspace mode (https://tailscale.com/kb/1112/userspace-networking/) and skip the public link. Needs a Tailscale account.
- **RunPod's proxy cuts connections after 100 seconds** of no response (https://docs.runpod.io/pods/configuration/expose-ports). Long agent jobs should stream or run in the background.
- **Abliterated models** have reduced safety filtering. Don't share the hub with others. Use the Cyber model only on targets you're authorized to test.
- **Browser agents** (phase 2) get their own Chrome profile with no real logins or saved cards, and must stop for your approval before any payment, purchase or terms.
