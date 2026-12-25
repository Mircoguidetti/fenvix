# Second way for `read_reports.py --short`, from the same report but with another tool and other fields where the report has two
# (the list of all the candidates instead of the chosen ones). Usage: jq -r -f read_reports.jq NAME.rapporto.json
def med: sort | (.[length / 2 - 1] + .[length / 2]) / 2;
(input_filename | sub(".*/"; "") | sub("\\.rapporto\\.json$"; "")) as $name
| ([.candidati[] | select(has("vcpl") and (.exchange // 0) == 0)]) as $plain
| ([.candidati[] | select(has("vcpl") and (.exchange // 0) > 0)]) as $early
| ([.scelti[].p] | sort) as $ps
| (.scelti | map({key: (.p | tostring), value: .}) | from_entries) as $chosen
| ([$ps[] as $p | [$plain[] | select(.p == $p) | .vcpl] | min]) as $alone
| ((.batches.exchange // 0) > 0) as $x
| $name,
  "instructions \([.conti[].istruzioni] | add)",
  (if $x then "exchange \(.batches.exchange), period \([.batches.period_per_fpga[]] | max)" else empty end),
  "cycle \([$ps[] as $p | $chosen[$p | tostring].vcpl] | max), per FPGA: \([$ps[] as $p | $chosen[$p | tostring].vcpl | tostring] | join(" "))",
  "calculation alone, best seed of each FPGA: \($alone | map(tostring) | join(" ")), slowest \($alone | max), median \($alone | med)",
  "most urgent instructions in one FPGA: \([$plain[].urgenti] | max)",
  (if $x then
    ([$ps[] as $p | .batches.cuts[$p | tostring][-1]]) as $s
    | "last sends of the chosen schedules: \($s | map(tostring) | join(" ")), from \($s | min) to \($s | max)",
      "period of each seed alone: \([($early | map(.seme) | unique)[] as $k | "seed \($k) latest send \([$early[] | select(.seme == $k) | .ultimo_xsend] | max) period \([$early[] | select(.seme == $k) | .period] | max)"] | join("; "))"
   else empty end)
