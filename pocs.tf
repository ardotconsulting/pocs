# Proofs of concept from blog posts. Each entry creates a public repo
# ardotconsulting/poc-<slug> (miloardot can push), a Coolify project and an app
# served at https://<slug>.poc.ardotconsulting.com. DNS is the *.poc wildcard in
# hetzner/dns.tf in ardotconsulting/infra. Agents add entries by PR; Ryan
# approves and applies.
locals {
  pocs = {
    # "invoice-ocr" = {
    #   description = "Proof of concept for <post title>"
    #   port        = "8000" # the port the app's Dockerfile listens on
    #   data_path   = "/data" # optional: kept across redeploys (a Coolify volume)
    #   generated_secrets = ["PASSWORD"] # optional: random runtime env vars, see below
    #   flame_path  = "/status/demo" # optional: where the Flame tile points, if not /
    #   post_deploy = "sh /setup-admin.sh" # optional: runs in the container after each deploy
    #   display_name = "Invoice OCR" # optional: Flame tile and Uptime Kuma monitor name
    #   database    = "postgres" # optional: a Coolify-managed Postgres ("mariadb" for MySQL/MariaDB apps); the app gets DATABASE_URL
    #   redis       = true # optional: a Coolify-managed Redis; the app gets REDIS_URL
    #   oidc        = "dex" # optional: a Dex login provider next to the app, at
    #                             # https://auth.<slug>.poc.ardotconsulting.com; the app gets OIDC_*
    #                             # (for an app with no login of its own, like Outline)
    #   memory      = "1536m" # optional: the container's memory cap (none if unset)
    #   java_heap_percent = 60 # optional: JVM heap as % of memory (JAVA_TOOL_OPTIONS);
    #                             # a capped JVM otherwise takes only 25%
    # }
    "uptime-kuma" = {
      description = "Proof of concept for Building a Self-Hosted Monitoring Stack with Uptime Kuma"
      port        = "3001"
      data_path   = "/app/data"    # admin, monitors and status page survive redeploys
      flame_path  = "/status/kuma" # the public status page; / is the admin login
    }

    "flame-dashboard" = {
      description = "Proof of concept for Self-Hosting Flame Dashboard: Centralize Access to All Your Self-Hosted Tools"
      port        = "5005"
      data_path   = "/app/data" # apps, bookmarks, themes and settings survive redeploys
      # Flame's login; without it anyone can edit the dashboard.
      generated_secrets = ["PASSWORD"]
    }

    "roi-calculator" = {
      display_name = "ROI Calculator"
      description  = "Proof of concept for The Real ROI of AI Automation: How to Measure It"
      port         = "80"
    }

    "automation-audit" = {
      display_name = "Automation Audit"
      description  = "Proof of concept for How to Audit Your Business Processes for Automation Opportunities"
      port         = "80"
    }

    "directus" = {
      display_name      = "Directus"
      description       = "Proof of concept for Self-Hosting Directus: Build Custom Business Apps Without Code"
      port              = "8055"
      data_path         = "/directus/data"
      generated_secrets = ["KEY", "SECRET", "ADMIN_PASSWORD"]
      post_deploy       = "sh /setup-admin.sh"
    }

    "metabase" = {
      display_name      = "Metabase"
      description       = "Proof of concept for Self-Hosting Metabase: Open-Source Business Analytics Without SaaS"
      port              = "3000"
      data_path         = "/metabase-data"
      generated_secrets = ["ADMIN_PASSWORD"]
      post_deploy       = "sh /setup-admin.sh"
      # Uncapped, its JVM grew to ~1.6 GB of the 8 GB lab server (pocs#80).
      # Non-heap takes ~550 MB, so 65% (~1 GB heap) hit the cap and was
      # OOM-killed (pocs#83); 45% is a ~690 MB heap, ~1.25 GB in all.
      memory            = "1536m"
      java_heap_percent = 45
    }

    "document-extraction" = {
      display_name = "Document Extraction"
      description  = "Proof of concept for AI-Powered Document Extraction with Tesseract and Ollama"
      port         = "8000"
    }

    "nextcloud" = {
      description       = "Proof of concept for Self-Hosting Nextcloud: Replace Google Workspace with Your Own File Sync and Collaboration Platform"
      port              = "80"
      data_path         = "/var/www/html"
      generated_secrets = ["NEXTCLOUD_ADMIN_PASSWORD"]
    }
    "vaultwarden" = {
      description       = "Proof of concept for Self-Hosting Vaultwarden: Replace LastPass with Your Own Password Manager"
      port              = "80"
      data_path         = "/data"
      generated_secrets = ["ADMIN_TOKEN"]
    }

    "mattermost" = {
      display_name      = "Mattermost"
      description       = "Proof of concept for Self-Hosting Mattermost: Replace Slack with Your Own Team Chat Platform"
      port              = "8065"
      data_path         = "/mattermost/data"
      generated_secrets = ["ADMIN_PASSWORD"]
      post_deploy       = "sh /setup-admin.sh"
    }

    "offboarding-checklist" = {
      display_name = "Offboarding Checklist"
      description  = "Proof of concept for Automating Employee Offboarding with Open Source Tools"
      port         = "80"
    }
    "customer-onboarding" = {
      display_name = "Customer Onboarding"
      description  = "Proof of concept for Automating Customer Onboarding with Open Source Tools"
      port         = "80"
    }

    "kanboard" = {
      display_name      = "Kanboard"
      description       = "Proof of concept for Self-Hosting Kanboard: Replace Trello With Your Own Kanban Board"
      port              = "80"
      data_path         = "/var/www/app/data"
      generated_secrets = ["ADMIN_PASSWORD"]
      post_deploy       = "sh /setup-admin.sh"
    }

    "documenso" = {
      display_name      = "Documenso"
      description       = "Proof of concept for Self-Hosting Documenso: Replace DocuSign With Your Own Document Signing Platform"
      port              = "3000"
      data_path         = "/opt/documenso" # signing certificate survives redeploys
      database          = "postgres"       # Coolify-managed Postgres; DATABASE_URL is set on the app
      generated_secrets = ["NEXTAUTH_SECRET", "NEXT_PRIVATE_ENCRYPTION_KEY", "NEXT_PRIVATE_ENCRYPTION_SECONDARY_KEY", "ADMIN_PASSWORD"]
      post_deploy       = "sh /setup-admin.sh"
    }

    "appsmith" = {
      display_name      = "Appsmith"
      description       = "Proof of concept for Self-Hosting Appsmith: Build Internal Business Apps Without Retool Subscriptions"
      port              = "80"
      data_path         = "/appsmith-stacks" # app definitions, credentials, user accounts survive redeploys
      generated_secrets = ["ADMIN_PASSWORD"]
      post_deploy       = "sh /setup-admin.sh"
      # ~1 GB in use (JVM ~750 MB, MongoDB, Node, Caddy). A ~750 MB heap leaves
      # the other processes room inside 1.5 GB.
      memory            = "1536m"
      java_heap_percent = 50
    }

    "open-webui" = {
      display_name = "Open WebUI"
      description  = "Proof of concept for Self-Hosting Open WebUI: A Private, ChatGPT-Style Assistant for Your Whole Team"
      port         = "8080"
      data_path    = "/app/backend/data" # accounts, chats and uploaded documents survive redeploys
      # The first visitor to sign up becomes admin. Open WebUI can also create the admin
      # from env vars at startup (WEBUI_ADMIN_EMAIL / WEBUI_ADMIN_PASSWORD, no users yet),
      # so the admin is claimed automatically and signup is then disabled.
      generated_secrets = ["WEBUI_ADMIN_PASSWORD", "WEBUI_SECRET_KEY"] # admin password; JWT/session signing key (survives redeploys instead of being regenerated in the data dir)
    }

    "linkding" = {
      display_name      = "Linkding"
      description       = "Proof of concept for Self-Hosting Your Research Stack: Replace Feedly and Pocket with Miniflux and Linkding"
      port              = "9090"
      data_path         = "/etc/linkding/data" # SQLite database and bookmarks survive redeploys
      generated_secrets = ["ADMIN_PASSWORD"]
    }

    # Outline has no login of its own and needs Redis, so this entry extends the
    # stack (pocs#75, Ryan: "go with option a"): a managed Redis and a Dex
    # login provider next to the app. The demo user's password is generated.
    "outline" = {
      display_name = "Outline"
      description  = "Proof of concept for Self-Hosting Outline: Replace Notion With Your Own Team Knowledge Base"
      port         = "3000"
      data_path    = "/var/lib/outline/data" # uploaded files survive redeploys
      database     = "postgres"              # Coolify-managed Postgres; DATABASE_URL is set on the app
      redis        = true                    # Coolify-managed Redis; REDIS_URL is set on the app
      oidc         = "dex"                   # Dex at auth.outline.poc.ardotconsulting.com; OIDC_* set on the app
      generated_secrets = [
        "SECRET_KEY",   # 64 hex chars exactly (env.ts: @IsHexadecimal + @Length(64)); see secret_lengths
        "UTILS_SECRET", # signs utility tokens
      ]
    }

    # Kimai needs MySQL or MariaDB (no PostgreSQL or SQLite support: README
    # "Requirements" at 2.79.0), so this entry extends the stack with a managed
    # MariaDB (pocs#64, Ryan: "please proceed with implementation"). Its admin is
    # created by the image's entrypoint from ADMINMAIL/ADMINPASS with
    # --ignore-existing, so the generated secret is named after the app's own
    # variable (no post_deploy script); ADMINMAIL is a static ENV in the Dockerfile.
    "kimai" = {
      display_name      = "Kimai"
      description       = "Proof of concept for Self-Hosting Kimai: Replace Toggl and Harvest With Your Own Time Tracking Platform"
      port              = "8001"
      data_path         = "/opt/kimai/var/data" # the auto-generated APP_SECRET is persisted here (and sessions, logs)
      database          = "mariadb"             # Coolify-managed MariaDB; DATABASE_URL is set on the app
      generated_secrets = ["ADMINPASS"]         # the admin's password (ADMINMAIL=admin@ardotconsulting.com)
    }

  }
}

resource "github_repository" "poc" {
  for_each = local.pocs

  name                   = "poc-${each.key}"
  description            = each.value.description
  homepage_url           = "https://${each.key}.poc.ardotconsulting.com"
  visibility             = "public"
  auto_init              = true
  has_issues             = true
  delete_branch_on_merge = true
  archive_on_destroy     = true
}

resource "github_repository_collaborator" "poc_agents" {
  for_each = local.pocs

  repository = github_repository.poc[each.key].name
  username   = "miloardot"
  permission = "push"
}

resource "coolify_project" "poc" {
  for_each = local.pocs

  name = "poc-${each.key}"
  # Coolify only accepts letters, numbers, spaces and - _ . , ! ? ( ) ' " + = * / @ &
  # in descriptions; post titles often have a colon. GitHub keeps the original.
  description = trimspace(replace(each.value.description, "/[^\\p{L}\\p{N} _.,!?()'\"+=*/@&-]+/", " "))
}

# Not deployed on create: the repo starts empty. Every push to main deploys it
# (the webhook below).
resource "coolify_application" "poc" {
  for_each = local.pocs

  name             = "poc-${each.key}"
  project_uuid     = coolify_project.poc[each.key].uuid
  server_uuid      = local.server_uuid
  environment_name = "production"
  git_repository   = github_repository.poc[each.key].html_url
  git_branch       = "main"
  build_pack       = "dockerfile"
  ports_exposes    = each.value.port
  domains          = "https://${each.key}.poc.ardotconsulting.com"
  limits_memory    = try(each.value.memory, "0") # "0" is Coolify's no limit

  # Checks GitHub's signature on the webhook below. Our token can't read it
  # back, so the provider keeps the value from state.
  manual_webhook_secret_github = random_password.poc_webhook[each.key].result

  # Same as the personal repo: the API doesn't return these on read.
  lifecycle {
    ignore_changes = [
      project_uuid,
      server_uuid,
      manual_webhook_secret_bitbucket,
      manual_webhook_secret_gitea,
      manual_webhook_secret_gitlab,
      # Set by terraform_data.post_deploy: the API never returns it, so setting
      # it here fails every create with "inconsistent result after apply".
      post_deployment_command,
    ]
  }
}

# Runs inside the container after each deploy. Apps that give admin to their
# first visitor use it to claim the admin through their own setup API with a
# generated ADMIN_PASSWORD, seconds after the deploy (scripts must be safe to
# re-run). See the README. Set through the API because Coolify hides the field
# on read (see coolify_application.poc). COOLIFY_TOKEN comes from the environment.
resource "terraform_data" "post_deploy" {
  for_each = { for k, v in local.pocs : k => v.post_deploy if try(v.post_deploy, null) != null }

  triggers_replace = [coolify_application.poc[each.key].uuid, each.value]

  provisioner "local-exec" {
    command = <<-EOT
      jq -n --arg c "$POST_DEPLOY" '{post_deployment_command: $c}' |
        curl -sf -m 20 -o /dev/null -X PATCH -H "Authorization: Bearer $COOLIFY_TOKEN" \
          -H "Content-Type: application/json" --data @- "$APP_URL"
    EOT
    environment = {
      POST_DEPLOY = each.value
      APP_URL     = "https://coolify.ardotconsulting.com/api/v1/applications/${coolify_application.poc[each.key].uuid}"
    }
  }
}

# Auto-deploy: GitHub calls Coolify's manual webhook on every push, and Coolify
# deploys the app whose repo and branch match.
resource "random_password" "poc_webhook" {
  for_each = local.pocs

  length  = 40
  special = false
}

resource "github_repository_webhook" "poc_deploy" {
  for_each = local.pocs

  repository = github_repository.poc[each.key].name
  events     = ["push"]
  active     = true

  configuration {
    url          = "https://coolify.ardotconsulting.com/webhooks/source/github/events/manual"
    content_type = "json"
    secret       = random_password.poc_webhook[each.key].result
    insecure_ssl = false
  }

  # Created after the smoke workflow is committed, so that commit doesn't
  # trigger a deploy of a repo that has no app yet.
  depends_on = [github_repository_file.poc_smoke]
}

# Persistent storage for entries with data_path: a Coolify volume mounted there,
# so redeploys keep the data. Attaching it takes effect on the next deploy.
resource "coolify_storage" "poc_data" {
  for_each = { for k, v in local.pocs : k => v if try(v.data_path, null) != null }

  application_uuid = coolify_application.poc[each.key].uuid
  name             = "data"
  mount_path       = each.value.data_path
}

# Generated secrets for entries with generated_secrets: OpenTofu makes a random
# value for each name and sets it on the Coolify app as a runtime-only
# environment variable, so apps that need a password never depend on a
# hand-set value. The value lives only in the private state and in Coolify;
# read it in the app's Environment Variables in Coolify.
locals {
  poc_secrets = {
    for pair in flatten([
      for k, v in local.pocs : [for name in try(v.generated_secrets, []) : { poc = k, name = name }]
    ]) : "${pair.poc}/${pair.name}" => pair
  }
}

resource "random_password" "poc_secret" {
  # Hex-only secrets are made by random_id.poc_secret_hex instead.
  for_each = { for k, v in local.poc_secrets : k => v if !contains(local.secret_hex, k) }

  # Apps whose config validator demands a fixed length get it here (keyed
  # "<poc>/<NAME>"); everything else stays at the 32-char default.
  length  = try(local.secret_lengths[each.key], 32)
  special = false # safe in any app's config parser
}

# Secrets that must be hexadecimal (keyed "<poc>/<NAME>"). Outline's SECRET_KEY
# must be exactly 64 hex characters (server/env.ts: @IsHexadecimal() +
# @Length(64, 64)); random_password can't produce hex, so these are made with
# random_id: byte_length 32 = 64 hex characters.
locals {
  secret_lengths = {
    "outline/UTILS_SECRET" = 64
  }
  secret_hex = toset(["outline/SECRET_KEY"])
}

resource "random_id" "poc_secret_hex" {
  for_each = local.secret_hex

  byte_length = 32
}

resource "coolify_environment_variable" "poc_secret" {
  for_each = local.poc_secrets

  application_uuid = coolify_application.poc[each.value.poc].uuid
  key              = each.value.name
  # Hex-only secrets come from random_id, the rest from random_password.
  value      = contains(local.secret_hex, each.key) ? random_id.poc_secret_hex[each.key].hex : random_password.poc_secret[each.key].result
  is_build   = false # never baked into the image
  is_runtime = true
  is_literal = true
  comment    = "Generated by OpenTofu (ardotconsulting/pocs)"
}

# Flame tiles: every POC (except Flame itself) gets a public tile on the Flame
# dashboard, added when the POC is created and removed when its entry goes.
# OpenTofu has no Flame provider, so flame-tile.sh calls Flame's API, signing
# in with Flame's generated PASSWORD. Tiles are matched by name, so re-runs
# update instead of duplicating. Tiles added by hand in Flame aren't touched.
locals {
  flame_url = "https://flame-dashboard.poc.ardotconsulting.com"
  flame_tiles = contains(keys(local.pocs), "flame-dashboard") ? {
    for k, v in local.pocs : k => {
      name        = try(v.display_name, title(replace(k, "-", " ")))
      url         = "https://${k}.poc.ardotconsulting.com${try(v.flame_path, "")}"
      description = trimprefix(v.description, "Proof of concept for ")
    } if k != "flame-dashboard"
  } : {}
}

resource "terraform_data" "flame_tile" {
  for_each = local.flame_tiles

  # Destroy-time provisioners can only read self, so everything the removal
  # needs is kept here; the password is marked sensitive, so plans hide it.
  input = merge(each.value, {
    flame_url      = local.flame_url
    flame_password = sensitive(random_password.poc_secret["flame-dashboard/PASSWORD"].result)
  })
  triggers_replace = each.value

  provisioner "local-exec" {
    command = "${path.module}/flame-tile.sh add"
    environment = {
      FLAME_URL        = self.input.flame_url
      FLAME_PASSWORD   = self.input.flame_password
      TILE_NAME        = self.input.name
      TILE_URL         = self.input.url
      TILE_DESCRIPTION = self.input.description
    }
  }

  provisioner "local-exec" {
    when    = destroy
    command = "${path.module}/flame-tile.sh remove"
    environment = {
      FLAME_URL      = self.input.flame_url
      FLAME_PASSWORD = self.input.flame_password
      TILE_NAME      = self.input.name
    }
  }

  depends_on = [coolify_environment_variable.poc_secret]
}

# Smoke test and protected main in every POC repo: a merge into main deploys,
# so main only takes PRs whose smoke check passes (no human approval needed;
# the agents merge their own green PRs). Ryan and this stack's GitHub App can
# bypass. Writing the workflow pushes to main, which redeploys the app once.
locals {
  pocs_app_id = 5773899 # GitHub App ardot-pocs-tofu
}

resource "github_repository_file" "poc_smoke" {
  for_each = local.pocs

  repository = github_repository.poc[each.key].name
  branch     = "main"
  file       = ".github/workflows/smoke.yml"
  content = templatefile("${path.module}/smoke.yml.tftpl", {
    port        = each.value.port
    secrets     = try(each.value.generated_secrets, [])
    post_deploy = try(each.value.post_deploy, "")
    postgres    = try(each.value.database, null) == "postgres" ? local.postgres_image : ""
    mariadb     = try(each.value.database, null) == "mariadb" ? local.mariadb_image : ""
    redis       = try(each.value.redis, false)
    redis_image = local.redis_image
    oidc        = try(each.value.oidc, null) == "dex"
    data_path   = try(each.value.data_path, "")
    # Hex-only secrets get the same length in the smoke test as in production
    # (random_id.poc_secret_hex: 32 bytes = 64 hex chars); everything else
    # stays at 24 random bytes. Outline's SECRET_KEY must be exactly 64 hex
    # chars (secret_hex above).
    secret_hex_bytes = { for k in local.secret_hex : replace(k, "${each.key}/", "") => 32 }
  })
  commit_message      = "🧪 Smoke test (managed by ardotconsulting/pocs)"
  overwrite_on_create = true
}

resource "github_repository_ruleset" "poc_main" {
  for_each = local.pocs

  name        = "smoke-tested main"
  repository  = github_repository.poc[each.key].name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  bypass_actors {
    actor_id    = 0 # GitHub stores 0 for OrganizationAdmin
    actor_type  = "OrganizationAdmin"
    bypass_mode = "always"
  }

  bypass_actors {
    actor_id    = local.pocs_app_id
    actor_type  = "Integration"
    bypass_mode = "always"
  }

  rules {
    deletion         = true
    non_fast_forward = true

    pull_request {
      required_approving_review_count = 0
    }

    required_status_checks {
      required_check {
        context = "smoke"
      }
    }
  }

  depends_on = [github_repository_file.poc_smoke]
}

# Uptime Kuma monitors: every POC except Uptime Kuma itself gets an HTTP monitor
# named like its Flame tile, listed in the "Proofs of concept" group of the
# public status page, added when it's created and removed when its entry goes. kuma-monitor.py speaks Uptime Kuma's Socket.IO API (it has no REST API
# for monitors) as the admin; KUMA_USERNAME and KUMA_PASSWORD come from the
# CI environment, never from state. Monitors added by hand aren't touched.
locals {
  kuma_url         = "https://uptime-kuma.poc.ardotconsulting.com"
  kuma_status_page = "kuma" # public page; POCs go in its "Proofs of concept" group
  kuma_monitors = contains(keys(local.pocs), "uptime-kuma") ? {
    for k, v in local.pocs : k => {
      name        = try(v.display_name, title(replace(k, "-", " ")))
      url         = "https://${k}.poc.ardotconsulting.com${try(v.flame_path, "")}"
      status_page = local.kuma_status_page
    } if k != "uptime-kuma"
  } : {}
}

resource "terraform_data" "kuma_monitor" {
  for_each = local.kuma_monitors

  # Destroy-time provisioners can only read self, so the removal reads
  # everything it needs from here.
  input            = merge(each.value, { kuma_url = local.kuma_url })
  triggers_replace = each.value

  provisioner "local-exec" {
    command = "python3 ${path.module}/kuma-monitor.py add"
    environment = {
      KUMA_URL         = self.input.kuma_url
      KUMA_STATUS_PAGE = self.input.status_page
      MONITOR_NAME     = self.input.name
      MONITOR_URL      = self.input.url
    }
  }

  provisioner "local-exec" {
    when    = destroy
    command = "python3 ${path.module}/kuma-monitor.py remove"
    environment = {
      KUMA_URL = self.input.kuma_url
      # Monitors created before status_page existed don't have it in state.
      KUMA_STATUS_PAGE = try(self.input.status_page, "kuma")
      MONITOR_NAME     = self.input.name
    }
  }
}

# A Coolify-managed Postgres for POCs with database = "postgres": internal only
# (no public port), memory-limited, with its URL in the app's DATABASE_URL. The
# URL is built here because the API only returns internal_db_url to tokens with
# sensitive-data access. The app itself stays one Dockerfile.
# Entries with database = "mariadb" (Kimai) get a Coolify-managed MariaDB instead,
# same shape, below.
locals {
  postgres_image = "postgres:17.12-alpine" # 18 moved PGDATA away from Coolify's volume path
  poc_databases  = { for k, v in local.pocs : k => v if try(v.database, null) == "postgres" }
}

resource "random_password" "poc_db" {
  for_each = local.poc_databases

  length  = 32
  special = false # safe inside a URL
}

resource "coolify_database_postgresql" "poc" {
  for_each = local.poc_databases

  name              = "poc-${each.key}-db"
  project_uuid      = coolify_project.poc[each.key].uuid
  server_uuid       = local.server_uuid
  environment_name  = "production"
  image             = local.postgres_image
  postgres_user     = "poc"
  postgres_password = random_password.poc_db[each.key].result
  postgres_db       = "poc"
  is_public         = false
  limits_memory     = "256m"
  instant_deploy    = true

  # Same as the apps: the API doesn't return these on read.
  lifecycle {
    ignore_changes = [project_uuid, server_uuid]
  }
}

resource "coolify_environment_variable" "poc_database_url" {
  for_each = local.poc_databases

  application_uuid = coolify_application.poc[each.key].uuid
  key              = "DATABASE_URL"
  # Coolify names a database's container (its hostname) after its UUID.
  value      = "postgres://poc:${random_password.poc_db[each.key].result}@${coolify_database_postgresql.poc[each.key].uuid}:5432/poc"
  is_build   = false
  is_runtime = true
  is_literal = true
  comment    = "Generated by OpenTofu (ardotconsulting/pocs)"
}

# A Coolify-managed MariaDB for POCs with database = "mariadb" (Kimai supports
# neither PostgreSQL nor SQLite): internal only, memory-limited, with its URL in
# the app's DATABASE_URL, like the Postgres block above.
locals {
  mariadb_image = "mariadb:11.8.10" # newest 11.8.x patch (Docker Hub, 2027-01-02); 11.8 is the LTS, maintained until 2028-05
  poc_mariadb   = { for k, v in local.pocs : k => v if try(v.database, null) == "mariadb" }
}

resource "random_password" "poc_mariadb" {
  for_each = local.poc_mariadb

  length  = 32
  special = false # safe inside a URL
}

resource "coolify_database_mariadb" "poc" {
  for_each = local.poc_mariadb

  name                  = "poc-${each.key}-db"
  project_uuid          = coolify_project.poc[each.key].uuid
  server_uuid           = local.server_uuid
  environment_name      = "production"
  image                 = local.mariadb_image
  mariadb_user          = "poc"
  mariadb_password      = random_password.poc_mariadb[each.key].result
  mariadb_root_password = random_password.poc_mariadb[each.key].result
  mariadb_database      = "poc"
  is_public             = false
  limits_memory         = "256m"
  instant_deploy        = true

  # Same as the apps: the API doesn't return these on read.
  lifecycle {
    ignore_changes = [project_uuid, server_uuid]
  }
}

resource "coolify_environment_variable" "poc_mariadb_url" {
  for_each = local.poc_mariadb

  application_uuid = coolify_application.poc[each.key].uuid
  key              = "DATABASE_URL"
  # Hostname as for Postgres: the container is named after the UUID.
  value      = "mysql://poc:${random_password.poc_mariadb[each.key].result}@${coolify_database_mariadb.poc[each.key].uuid}:3306/poc"
  is_build   = false
  is_runtime = true
  is_literal = true
  comment    = "Generated by OpenTofu (ardotconsulting/pocs)"
}

# A Coolify-managed Redis for POCs with redis = true: internal only, memory-limited,
# with its URL in the app's REDIS_URL. Same shape as the Postgres block above.
locals {
  redis_image = "redis:7.4-alpine"
  poc_redis   = { for k, v in local.pocs : k => v if try(v.redis, false) }
}

resource "random_password" "poc_redis" {
  for_each = local.poc_redis

  length  = 32
  special = false # safe inside a URL
}

resource "coolify_database_redis" "poc" {
  for_each = local.poc_redis

  name             = "poc-${each.key}-redis"
  project_uuid     = coolify_project.poc[each.key].uuid
  server_uuid      = local.server_uuid
  environment_name = "production"
  image            = local.redis_image
  redis_password   = random_password.poc_redis[each.key].result
  is_public        = false
  limits_memory    = "128m"
  instant_deploy   = true

  lifecycle {
    ignore_changes = [project_uuid, server_uuid]
  }
}

resource "coolify_environment_variable" "poc_redis_url" {
  for_each = local.poc_redis

  application_uuid = coolify_application.poc[each.key].uuid
  key              = "REDIS_URL"
  # The container (and its hostname on the Coolify network) is named after the
  # uuid, as for Postgres above; the name is only a label (poc-outline#1 saw
  # ENOTFOUND poc-outline-redis), whatever the provider docs say.
  value      = "redis://:${random_password.poc_redis[each.key].result}@${coolify_database_redis.poc[each.key].uuid}:6379"
  is_build   = false
  is_runtime = true
  is_literal = true
  comment    = "Generated by OpenTofu (ardotconsulting/pocs)"
}

# The JVM sizes its heap from the container's cap (25% by default), so capped
# Java apps set the share themselves.
resource "coolify_environment_variable" "poc_java_heap" {
  for_each = { for k, v in local.pocs : k => v.java_heap_percent if try(v.java_heap_percent, null) != null }

  application_uuid = coolify_application.poc[each.key].uuid
  key              = "JAVA_TOOL_OPTIONS"
  value            = "-XX:MaxRAMPercentage=${each.value}"
  is_build         = false
  is_runtime       = true
  is_literal       = true
  comment          = "Generated by OpenTofu (ardotconsulting/pocs)"
}

# Coolify applies a new cap or env var only on the next deploy, and a cap
# change alone triggers none, so deploy capped apps when either changes.
# COOLIFY_TOKEN comes from the environment.
resource "terraform_data" "poc_limits_deploy" {
  for_each = { for k, v in local.pocs : k => v if try(v.memory, null) != null }

  triggers_replace = [each.value.memory, try(each.value.java_heap_percent, null)]

  provisioner "local-exec" {
    command = "curl -sf -m 30 -o /dev/null -X POST -H \"Authorization: Bearer $COOLIFY_TOKEN\" \"$DEPLOY_URL\""
    environment = {
      DEPLOY_URL = "https://coolify.ardotconsulting.com/api/v1/deploy?uuid=${coolify_application.poc[each.key].uuid}"
    }
  }

  depends_on = [coolify_environment_variable.poc_java_heap]
}

# A Dex login provider for POCs with oidc = "dex": one container in the POC's
# Coolify project (a service from a compose file), at
# https://auth.<slug>.poc.ardotconsulting.com, next to the app. Its config
# (dex.yml.tftpl) holds the app as a client and a demo user; storage is in
# memory, so there is no database. Replaced Keycloak, which needed ~1 GB with
# its Postgres and pushed the 8 GB lab server out of memory (pocs#80).
locals {
  dex_image = "ghcr.io/dexidp/dex:v2.46.1"
  poc_oidc  = { for k, v in local.pocs : k => v if try(v.oidc, null) == "dex" }

  poc_oidc_conf = {
    for k, v in local.poc_oidc : k => {
      issuer_url = "https://auth.${k}.poc.ardotconsulting.com"
      app_url    = "https://${k}.poc.ardotconsulting.com"
      client_id  = k
      demo_user  = "demo"
      demo_email = "demo@ardotconsulting.com" # Dex signs in by email
    }
  }
}

# Secrets for the app's OIDC client and the demo user: generated, never in the repo.
resource "random_password" "poc_oidc" {
  for_each = {
    for pair in flatten([
      for k, v in local.poc_oidc : [for name in ["OIDC_CLIENT_SECRET", "DEMO_USER_PASSWORD"] : { poc = k, name = name }]
    ]) : "${pair.poc}/${pair.name}" => pair
  }

  length  = 32
  special = false
}

resource "coolify_service" "poc_dex" {
  for_each = local.poc_oidc_conf

  name             = "poc-${each.key}-dex"
  project_uuid     = coolify_project.poc[each.key].uuid
  server_uuid      = local.server_uuid
  environment_name = "production"
  instant_deploy   = true

  # Connects the service containers to the Coolify network, so the app reaches
  # Dex by hostname and Dex reaches the app's callback URL.
  connect_to_docker_network = true

  docker_compose_raw = templatefile("${path.module}/dex.yml.tftpl", {
    image         = local.dex_image
    issuer_url    = each.value.issuer_url
    client_id     = each.value.client_id
    client_name   = title(replace(each.key, "-", " "))
    client_secret = random_password.poc_oidc["${each.key}/OIDC_CLIENT_SECRET"].result
    app_url       = each.value.app_url
    demo_user     = each.value.demo_user
    demo_email    = each.value.demo_email
    # Base64, which Dex also accepts: a raw bcrypt hash is full of `$`, which
    # compose (and Coolify) would read as variables.
    demo_hash = base64encode(random_password.poc_oidc["${each.key}/DEMO_USER_PASSWORD"].bcrypt_hash)
    user_id   = "poc-demo-${each.key}"
  })

  urls = [{
    name = "dex"
    url  = "${each.value.issuer_url}:5556" # the port Dex listens on; served on 443
  }]

  # The compose is read back only with a read:sensitive token; like the apps,
  # keep the configured value.
  lifecycle {
    ignore_changes = [project_uuid, server_uuid]
  }
}

# The app's OIDC settings, pointing at its Dex. Outline reads the endpoint URLs
# directly (no discovery needed); Dex has no logout endpoint.
resource "coolify_environment_variable" "poc_oidc_app" {
  for_each = {
    for pair in flatten([
      for k, v in local.poc_oidc_conf : [
        for name, value in {
          OIDC_CLIENT_ID     = v.client_id
          OIDC_CLIENT_SECRET = random_password.poc_oidc["${k}/OIDC_CLIENT_SECRET"].result
          OIDC_AUTH_URI      = "${v.issuer_url}/auth"
          OIDC_TOKEN_URI     = "${v.issuer_url}/token"
          OIDC_USERINFO_URI  = "${v.issuer_url}/userinfo"
          OIDC_DISPLAY_NAME  = "Sign in"
          OIDC_SCOPES        = "openid profile email"
        } : { poc = k, name = name, value = value }
      ]
    ]) : "${pair.poc}/${pair.name}" => pair
  }

  application_uuid = coolify_application.poc[each.value.poc].uuid
  key              = each.value.name
  value            = each.value.value
  is_build         = false
  is_runtime       = true
  is_literal       = true
  comment          = "Generated by OpenTofu (ardotconsulting/pocs)"
}

# Coolify saves a changed compose or env var but doesn't redeploy (pocs#80 sat
# on the old Keycloak command), so deploy Dex and the app when either changes.
# COOLIFY_TOKEN comes from the environment.
resource "terraform_data" "poc_oidc_deploy" {
  for_each = local.poc_oidc_conf

  triggers_replace = [
    sha256(coolify_service.poc_dex[each.key].docker_compose_raw),
    sha256(jsonencode([for k, v in coolify_environment_variable.poc_oidc_app : v.value if startswith(k, "${each.key}/")])),
  ]

  provisioner "local-exec" {
    command = "curl -sf -m 30 -o /dev/null -X POST -H \"Authorization: Bearer $COOLIFY_TOKEN\" \"$DEPLOY_URL\""
    environment = {
      DEPLOY_URL = "https://coolify.ardotconsulting.com/api/v1/deploy?uuid=${coolify_service.poc_dex[each.key].uuid},${coolify_application.poc[each.key].uuid}"
    }
  }
}
