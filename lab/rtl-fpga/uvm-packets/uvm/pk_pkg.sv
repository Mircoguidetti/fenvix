// UVM half of the packet bench, on top of the classes of today's bench (uvm-reference-bench/uvm), which are used as they are:
// configuration, scoreboard, environment and test. Only what touched the chip at every cycle is replaced, through the factory.
package pk_pkg;
  import uvm_pkg::*;
  import bench_types::*;
  import bench_pkg::*;
  import pk_types::*;
  import pk_sim::*;
`ifndef uvm_component_utils
  `include "uvm_macros.svh"
`endif
  `include "pk_log.svh"
  `include "pk_agents.svh"
  `include "pk_test.svh"
endpackage
