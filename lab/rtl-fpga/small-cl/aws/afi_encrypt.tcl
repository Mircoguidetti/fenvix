# Way (a2): an encrypted copy of the finished circuit, the one that was built and checked in clear.
# Use: vivado -mode batch -source afi_encrypt.tcl -tclargs <routed checkpoint> <encrypted copy>
# write_checkpoint -encrypt takes the public key of AMD that Vivado has inside (UG835) and wants the whole design open.
lassign $argv from to
if {[catch {
  open_checkpoint $from
  write_checkpoint -force -encrypt $to
} e]} { puts "FNX|afi_copia|Vivado: [string range [string map {"\n" " "} $e] 0 200]"; exit 1 }
puts "FNX|afi_copia|scritta"
