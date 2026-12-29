## Full-Lifecycle Engineering & Quality Gates

What makes **PredictBall** special to me is not just learning **Go** and pairing it with **Angular 20**—it is putting a complete, production-grade development and testing lifecycle around a personal project:

- **PR-triggered E2E smoke tests**: Commenting `/test https://<host>.<tailnet>.ts.net` on a Pull Request invokes the reusable workflow in [PredictBallTests](https://github.com/kjnowicki/PredictBallTests), runs Playwright + TypeScript Page Object specs against a live Tailscale dev environment, and reports status directly as a PR check with HTML report artifacts.
- **Sibling-branch contract**: When an intentional change alters UI flows or validation rules, matching branch names across `PredictBall` and `PredictBallTests` keep baseline checks honest while validating the updated behavior before merging both PRs together.
- **Deterministic test environments**: An `OFFLINE_MOCK_MODE` Docker setup lets both local development and the nightly test environment run reliably without hitting live Football-Data API quotas.
- **Automated deployment**: Nightly test deploys and controlled production deploys ship the Angular UI via FTP and the Go backend binary to Hetzner—removing release stress so I can focus on UX, security, cost-efficiency, and new features.
