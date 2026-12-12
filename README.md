# HE-OS

HE-OS is a business operating system that runs on your Mac with Claude. It plans, writes, checks and publishes your content and keeps track of your sales.

## How it works

One master agent, **HE-OS Core**, takes a goal and runs it through five steps: **Goal → Plan → Execute → Review → Improve**. It hands the work to 12 specialist agents:

| # | Agent | What it does |
|---|---|---|
| 01 | Architect | Plans the week and breaks goals into tasks |
| 02 | Builder | Writes, fixes and tests automations |
| 03 | Researcher | Watches competitors, reviews and trends |
| 04 | Media Buyer | Plans boosts and ads, tracks return on spend |
| 05 | Creator | Makes posts, carousels, stories, reels and scripts |
| 06 | Operator | Runs the daily schedule, briefs and dashboard |
| 07 | Marketer | Publishes and distributes across your channels |
| 08 | Sales | Runs outreach, follow-ups and reorder emails |
| 09 | Memory | Remembers what was done and what worked |
| 10 | Critic | Checks everything for quality and compliance |
| 11 | Evolver | Reviews each week's results and improves the system |
| 12 | Guardian | Watches system health, tokens and approvals |

Give it a goal with one command, for example `/heos get 20 orders this week`. Anything that publishes, spends money or contacts a customer waits for your approval.

**Private release.** The download is encrypted. You need a personal install key to install it. If you don't have one, you can't install HE-OS.

## Install (Mac)

1. Open **Terminal** (press Cmd + Space, type `Terminal`, press Enter).
2. Paste this line and press Enter:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/lacerdareis-ai/he-os/main/install.sh | bash
   ```

3. Paste your install key when asked (it looks like `HEOS-1-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX`). The key stays hidden as you type.
4. The setup wizard starts. It asks for:
   - **Your API keys.** These connect HE-OS to your accounts (Claude, your store, your social networks). They are saved only on your Mac, in `~/HE-OS/.env`.
   - **Your brand.** Name, story, customer, voice, colors and channels.
   - **Your products.** Name, price, link, description and the claims you can prove.
5. When setup ends, open the Claude app, go to **Code**, open the `HE-OS` folder in your home folder and say:
   > Read HE-OS-SETUP.md and finish setting up HE-OS for my business.

Everything that publishes stays paused until you approve it.

## Update

Run the same install line again with your key. Your API keys and brand files are kept.

## Change your answers

Edit the files in `~/HE-OS/brand/`, or run the wizard again:

```bash
bash ~/HE-OS/setup/onboard.sh
```

## Keep your key private

Your key is personal. Don't share it or post it. If it stops working, ask the person who gave it to you.
