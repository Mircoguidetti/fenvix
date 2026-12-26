# Second way for compare.py. Usage: jq -r -s -f compare.jq FIRST.rapporto.json SECOND.rapporto.json
def pct(a; b): (100 * (b - a) / a) as $x | (if $x >= 0 then "+" else "-" end) + (($x | fabs) * 10 | round | . / 10 | tostring | if test("\\.") then . else . + ".0" end) + " %";
def sgn: if . >= 0 then "+\(.)" else "\(.)" end;
def one: (. * 10 | round | . / 10 | tostring | if test("\\.") then . else . + ".0" end);
. as [$a, $b]
| [$a, $b | [.candidati[] | select(has("vcpl") and (.exchange // 0) == 0)]] as [$pa, $pb]
| [$a, $b | [.candidati[] | select(has("vcpl") and (.exchange // 0) > 0)]] as [$ea, $eb]
| ([$pa[].p] | unique) as $fp | (([$pa[].seme] | unique) - (([$pa[].seme] | unique) - ([$pb[].seme] | unique))) as $seeds
| [$a, $b | [.conti[].istruzioni] | max] as [$ia, $ib]
| [$a, $b | [.conti[].istruzioni] | add / length] as [$ma, $mb]
| [$pa, $pb | . as $p | [$fp[] as $f | [$p[] | select(.p == $f) | .vcpl] | min] | max] as [$ba, $bb]
| "fullest FPGA: \($ia) -> \($ib) (\(pct($ia; $ib))); above the mean: \(100 * ($ia / $ma - 1) | one) % -> \(100 * ($ib / $mb - 1) | one) %",
  "calculation, best seed of each FPGA: \($ba) -> \($bb) (\(pct($ba; $bb)), \($bb - $ba | sgn) cycles)",
  ($seeds[] as $k | [$pa, $pb | [.[] | select(.seme == $k) | .vcpl] | max] as [$x, $y] | "calculation, seed \($k) alone: \($x) -> \($y) (\(pct($x; $y)))"),
  ([["first", $pa], ["second", $pb]][] as [$n, $p] | "calculation, widest distance between the seeds of one FPGA, \($n): \([$fp[] as $f | [$p[] | select(.p == $f) | .vcpl] | max - min] | max)"),
  ([["first", $a], ["second", $b]][] as [$n, $d] | [$d.scelti[] | 100 * (.programma / (.istruzioni / 324) - 1)] as $o | "longest program of a core above the mean of its FPGA (324 cores), \($n): \($o | min | one)-\($o | max | one) %"),
  (if ($ea | length) > 0 and ($eb | length) > 0 then
    ([$a, $b | [.batches.period_per_fpga[]] | max] as [$x, $y] | "period with the exchange: \($x) -> \($y) (\(pct($x; $y)), \($y - $x | sgn) cycles)"),
    ($seeds[] as $k | [$ea, $eb | [.[] | select(.seme == $k) | .period] | max] as [$x, $y] | "period, seed \($k) alone: \($x) -> \($y) (\(pct($x; $y)))"),
    ([["first", $a], ["second", $b]][] as [$n, $d] | ($d.batches.exchange + $d.opzioni.L) as $add
     | "\($n): longest exchange road \([$d.scelti[] | .ultimo_xsend + $add] | max), period \([$d.batches.period_per_fpga[]] | max); FPGAs held by their own calculation: \([$d.scelti[] | select(.vcpl > .ultimo_xsend + $add) | .p] | sort | map(tostring) | join(" ") | if . == "" then "none" else . end)"),
    ([["first", $ea], ["second", $eb]][] as [$n, $e]
     | ([$fp[] as $f | {f: $f, s: [$e[] | select(.p == $f)] | sort_by(.seme) | map(.ultimo_xsend)}]) as $rows
     | ($rows[] | "last sends, \($n), FPGA \(.f): \(.s | map(tostring) | join(" "))"),
       (($rows | sort_by(-(.s | min)) | .[:2]) as $late | ($rows | sort_by(-(.s | min)) | .[2:] | map(.s[]) ) as $rest | ($late | map(.s[])) as $top
        | "last sends, \($n): all \([$rows[].s[]] | min)-\([$rows[].s[]] | max); the two latest FPGAs \($late[0].f) and \($late[1].f): \($top | min)-\($top | max); the other six: \($rest | min)-\($rest | max); from the latest to the other six: \(([$late[].s | min] | max) - ($rest | max)) with the best seed, \(($top | max) - ($rest | max)) with the worst"))
   else empty end)
