# Content inventory

Status as of 22 December 2026. **Nothing is approved for publication yet.**
Everything below is a draft (`published: false`) or an unverified fact until the owner confirms it.

## Supplied facts

| Fact | Where it is stored | Shown publicly? | Needed before publishing |
| --- | --- | --- | --- |
| Name, location (Hyderabad), headline | `_data/profile.yml` | Yes, once the site is live | Approve wording |
| Biography | `_data/profile.yml` → `bio` | Yes, once live | Approve wording (it is a draft) |
| 14+ years' experience | profile highlight | No (`verified: false`) | Confirm the figure |
| Deputy Manager, Deloitte USI, 2017–present | `_career/2017-deloitte-usi.md` | No (draft) | Confirm title and dates. Optional verified, non-confidential highlights |
| Senior Financial Analyst, Berkadia, 2012–2017 | `_career/2012-berkadia.md` | No (draft) | Confirm |
| Management Executive, Chemcrown Exports, 2010 | `_career/2010-chemcrown-exports.md` | No (draft) | Confirm |
| OSCP, 2024 | `_certifications/oscp.md` + highlight | No (draft) | Confirm the year or exact date. Optional verification link or redacted image |
| TryHackMe top 2% | `_achievements/tryhackme-top-2-percent.md` + highlight | No (draft) | **Public profile link as proof** |
| Shotokan Karate black belt | `_sports/shotokan-karate.md` + highlight | No (draft) | Confirm. Optional grade, dojo, photos |
| Boxing practitioner | `_sports/boxing.md` | No (draft) | Optional details and photos |
| Kitna Android app + Play Store link | `_apps/kitna.md` | No (draft) | Approve. **Supplied logo**, screenshots, technology stack |
| JD Arts | `_creative/jd-arts.md` | No (draft) | Description, cover image, work samples, channel links |
| Skills and interests | `_data/skills.yml`, profile `interests` | Yes, once live | Approve list |

## Draft roadmap items (not yet done)

These are honest plans, marked **Planned** or **In progress**. None is claimed as completed.

| Item | File | Status |
| --- | --- | --- |
| EERP Enterprise DevSecOps | `_projects/eerp-devsecops.md` | in-progress (as given in the brief), featured |
| EERP Application Security Assessment | `_projects/eerp-appsec-assessment.md` | planned |
| Enterprise Vulnerability Management and Reporting | `_projects/vulnerability-management.md` | planned |
| Secure AWS Infrastructure Architecture | `_projects/secure-aws-architecture.md` | planned |
| Threat Modelling and Secure Design | `_projects/threat-modelling.md` | planned |
| Software Supply Chain Security: SBOM and Artifact Trust | `_projects/supply-chain-security.md` | planned |
| Secure AI Application Design and Evaluation | `_projects/secure-ai-applications.md` | planned |
| Security Automation and Reporting Framework | `_projects/security-automation-framework.md` | planned |
| Tool ideas: VulnTrack, SecReport, ThreatMapper, SBOM Analyzer, ASVS Tracker, SecurityGate | `_tools/*.md` | planned (ideas only) |

## Blog backlog (no posts written)

Create each one with `ruby scripts/new.rb post "Title"` when you start writing it.

- SAST, DAST and SCA: when and why to use each
- IDOR, BOLA and BFLA: differences and secure authorization design
- Enterprise DevSecOps pipeline architecture
- OWASP ASVS and secure software development
- STRIDE threat modelling for enterprise applications
- Vulnerability prioritization, ownership and remediation SLAs
- SBOM and software artifact integrity
- My learning journey in cybersecurity
- Building Kitna and lessons in application development
- Lessons from martial arts and continuous learning

## Missing assets

| Asset | Put it in | Then set |
| --- | --- | --- |
| Portrait photo (optional) | `assets/images/profile/portrait.jpg` | `portrait:` in `_data/profile.yml` |
| Resume PDF (no phone or address) | `assets/documents/resume.pdf` | `resume:` in `_data/profile.yml` |
| Kitna logo (the supplied gold rupee coin with green split segments) and screenshots | `assets/images/applications/kitna/` | `image:` and `screenshots:` in `_apps/kitna.md` |
| OSCP image (redacted, optional) | `assets/images/certificates/` | `image:` in `_certifications/oscp.md` |
| Sports photos | `assets/images/sports/` | `photos:` in the `_sports/` files |
| JD Arts artwork | `assets/images/gallery/` | `gallery:` in `_creative/jd-arts.md`, or `_gallery/` entries |
| Public links: GitHub, LinkedIn, TryHackMe, JD Arts, email (optional) | — | `_data/social.yml` |
| GitHub username | — | `url:` in `_config.yml` and the repository name |
| Education (optional) | — | `education:` in `_data/profile.yml` |

## Approved for publication

_Nothing yet._ When the owner approves an item, set `published: true` (or `verified: true` for highlights) and record it here.
