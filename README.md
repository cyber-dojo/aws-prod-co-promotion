# Release/Promotion workflow

Workflow to use [Kosli](https://kosli.com) find out which Artifacts:
- Are running in the cyber-dojo https://beta.cyber-dojo.org aws-beta staging Environment.
- Are NOT running in the cyber-dojo https://cyber-dojo.org aws-prod production Environment.
- Deploys them all, in parallel, after approval, into the latter.
- Records this release/promotion in a dedicated Kosli Flow.
- [Read blogpost](https://www.kosli.com/blog/a-release-workflow-in-kosli/)

```bash
./bin/promotions.sh -h
```

```
Use: bin/promotions.sh [-h]

Prints, as JSON, one entry per Artifact to promote from aws-beta to aws-prod.
Gets the snapshot diff from Kosli with bin/create_snapshot_diff_json.sh
and runs bin/promotions.py on it only if that Kosli call succeeds.
Needs KOSLI_API_TOKEN, as the cyber-dojo Kosli org is private.

Also writes all-annotations.txt (git-ignored) to the current directory.
It holds one --annotate "<service>_diff_URL=<url>" flag per promotion,
each <url> being that promotion's deployment_diff_url. The workflows pass
these flags to kosli attest generic with $(cat all-annotations.txt).

Options:
  -h    Show this help

Example:
  KOSLI_API_TOKEN=<token> bin/promotions.sh
```

Example:

```bash
make promotions
```

```json
[
    { 
        "incoming_image_name": "244531986313.dkr.ecr.eu-central-1.amazonaws.com/nginx:fa32058@sha256:0fd1eae4a2ab75d4d08106f86af3945a9e95b60693a4b9e4e44b59cc5887fdd1",
        "incoming_fingerprint": "0fd1eae4a2ab75d4d08106f86af3945a9e95b60693a4b9e4e44b59cc5887fdd1",
        "incoming_repo_url": "https://github.com/cyber-dojo/nginx/",
        "incoming_repo_name": "nginx",
        "incoming_commit_sha": "fa32058a046015786d1589e16af7da0973f2e726",
        "incoming_flow": "nginx-ci",
        "incoming_ci": "github",
        "incoming_raw_snyk_policy_url": "https://raw.githubusercontent.com/cyber-dojo/nginx/fa32058a046015786d1589e16af7da0973f2e726/.snyk",
        "outgoing_image_name": "244531986313.dkr.ecr.eu-central-1.amazonaws.com/nginx:e92d83d@sha256:0f803b05be83006c77e8c371b1f999eaabfb2feca9abef64332633362b36ca94",
        "outgoing_fingerprint": "0f803b05be83006c77e8c371b1f999eaabfb2feca9abef64332633362b36ca94",
        "outgoing_repo_url": "https://github.com/cyber-dojo/nginx",
        "outgoing_repo_name": "nginx",
        "outgoing_commit_sha": "e92d83d1bf0b1de46205d5e19131f1cee2b6b3da",
        "outgoing_flow": "nginx-ci",
        "outgoing_ci": "github",
        "outgoing_raw_snyk_policy_url": "https://raw.githubusercontent.com/cyber-dojo/nginx/e92d83d1bf0b1de46205d5e19131f1cee2b6b3da/.snyk",
        "deployment_diff_url": "https://github.com/cyber-dojo/nginx/compare/fa32058a046015786d1589e16af7da0973f2e726...e92d83d1bf0b1de46205d5e19131f1cee2b6b3da"
    },
    {
        "incoming_image_name": "244531986313.dkr.ecr.eu-central-1.amazonaws.com/web:ed1878b@sha256:337fa91d02fa59729aca2941bbfebf999d1c5ae74b1492a4c99a33a925c7f052",
        "incoming_fingerprint": "337fa91d02fa59729aca2941bbfebf999d1c5ae74b1492a4c99a33a925c7f052",
        "incoming_repo_url": "https://github.com/cyber-dojo/web/",
        "incoming_repo_name": "web",
        "incoming_commit_sha": "ed1878bd4aba3cada1e6ae7bc510f6354c61c484",
        "incoming_flow": "web-ci",
        "incoming_ci": "github",
        "incoming_raw_snyk_policy_url": "https://raw.githubusercontent.com/cyber-dojo/web/ed1878bd4aba3cada1e6ae7bc510f6354c61c484/.snyk",
        "outgoing_image_name": "244531986313.dkr.ecr.eu-central-1.amazonaws.com/web:5db3d66@sha256:49cfb0d0696a9934e408ff20eaeea17ba87924ea520963be2021134814a086cc",
        "outgoing_fingerprint": "49cfb0d0696a9934e408ff20eaeea17ba87924ea520963be2021134814a086cc",
        "outgoing_repo_url": "https://github.com/cyber-dojo/web",
        "outgoing_repo_name": "web",
        "outgoing_commit_sha": "5db3d66084de99c0b9b3847680de78ea01f63643",
        "outgoing_flow": "web-ci",
        "outgoing_ci": "github",
        "outgoing_raw_snyk_policy_url": "https://raw.githubusercontent.com/cyber-dojo/web/5db3d66084de99c0b9b3847680de78ea01f63643/.snyk",
        "deployment_diff_url": "https://github.com/cyber-dojo/web/compare/ed1878bd4aba3cada1e6ae7bc510f6354c61c484...5db3d66084de99c0b9b3847680de78ea01f63643"
    },
    ...
]
```

When there are no promotion Artifacts, the echoed JSON will be an empty array.

```bash
make promotions
```

```json
[]
```

The promotions run in parallel, but these deployments are all to the _same_ EC2 instance (to save money).
This means when deploying a lot of services at the same time, some of them become blocked, as they can’t update the network routes. 
As some of the services successfully deploy, the networking routes become available, and the blocked services complete.
If they do not unblock in time (there are various timeouts), then a deployment can fail.
