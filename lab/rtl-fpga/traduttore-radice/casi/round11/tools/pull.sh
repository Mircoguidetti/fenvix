# pull.sh RUN: logs of the finished jobs of a run into gh/RUN/
cd /tmp/cr/b3; R=$1; mkdir -p gh/$R
gh api "repos/mircoguidetti/fenvix/actions/runs/$R/jobs?per_page=50" --jq '.jobs[] | select(.status=="completed") | "\(.name|gsub("[^0-9]";"")) \(.conclusion) \(.id)"' | while read n c i; do [[ -z "$i" || -s gh/$R/$n.txt ]] && continue; gh api repos/mircoguidetti/fenvix/actions/jobs/$i/logs | sed 's/^[^ ]* //' > gh/$R/$n.txt; echo "part $n $c"; done
gh api "repos/mircoguidetti/fenvix/actions/runs/$R/jobs?per_page=50" --jq '[.jobs[].status]|group_by(.)|map("\(.[0]) \(length)")|join(", ")'
