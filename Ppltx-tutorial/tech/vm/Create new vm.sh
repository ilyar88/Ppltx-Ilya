gcloud compute instances create vm-ppltx-dev \
    --project=my-udemy-sql-s3 \
    --zone=us-central1-f \
    --machine-type=e2-micro \
    --network-interface=network-tier=PREMIUM,stack-type=IPV4_ONLY,subnet=default \
    --metadata=enable-osconfig=TRUE \
    --maintenance-policy=MIGRATE \
    --provisioning-model=STANDARD \
    --service-account=292602953516-compute@developer.gserviceaccount.com \
    --scopes=https://www.googleapis.com/auth/cloud-platform \
    --tags=http-server,https-server \
    --create-disk=auto-delete=yes,boot=yes,device-name=vm-ppltx-dev,image=projects/debian-cloud/global/images/debian-13-trixie-v20261208,mode=rw,size=10,type=pd-balanced \
    --no-shielded-secure-boot \
    --shielded-vtpm \
    --shielded-integrity-monitoring \
    --labels=goog-ops-agent-policy=v2-template-1-7-0,goog-ec-src=vm_add-gcloud \
    --reservation-affinity=any \
&& \
printf 'agentsRule:\n  packageState: installed\n  version: latest\ninstanceFilter:\n  inclusionLabels:\n  - labels:\n      goog-ops-agent-policy: v2-template-1-7-0\n' > config.yaml \
&& \
gcloud compute instances ops-agents policies create goog-ops-agent-v2-template-1-7-0-us-central1-f \
    --project=my-udemy-sql-s3 \
    --zone=us-central1-f \
    --file=config.yaml \
&& \
gcloud compute resource-policies create snapshot-schedule default-schedule-1 \
    --project=my-udemy-sql-s3 \
    --region=us-central1 \
    --max-retention-days=14 \
    --on-source-disk-delete=keep-auto-snapshots \
    --daily-schedule \
    --start-time=14:00 \
&& \
gcloud compute disks add-resource-policies vm-ppltx-dev \
    --project=my-udemy-sql-s3 \
    --zone=us-central1-f \
    --resource-policies=projects/my-udemy-sql-s3/regions/us-central1/resourcePolicies/default-schedule-1