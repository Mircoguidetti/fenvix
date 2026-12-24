// Shared by the parts of the packet bench that are not synthesizable, and the calls to the C part (pk_host.cpp).
package pk_sim;
  import pk_types::*;
  bit          push = 0;                    // changes at a stop: every tap pushes its records
  event        ready;                       // the records are in the host: UVM may work
  int unsigned cycle;                       // last cycle done, as the logic counts
  int          open_n [130];                // open requests of each agent at the stop
  stats_t      stats [130];
  bit          stub_result, stub_done;      // plain mmio logic, one agent only
  bit [31:0]   stub_code;
  import "DPI-C" function longint pk_clock();
  import "DPI-C" function int  pk_table(string file);
  import "DPI-C" function void pk_stop_begins(int cycle);
  import "DPI-C" function void pk_push_tile(int agent, int ring, bit [81:0] head);
  import "DPI-C" function void pk_push_word(int beat, longint data);
  import "DPI-C" function void pk_push_bus(int agent, int cycle, bit [87:0] head);
  import "DPI-C" function void pk_push_bank(int bank, int mask, longint data);
  import "DPI-C" function void pk_push_error(int agent, longint err, bit [319:0] text);
  import "DPI-C" function void pk_push_ring();
  import "DPI-C" function void pk_push_slots(int bus, int last_slot);
  import "DPI-C" function int  pk_next(output int agent, output int cycle, output int opcode, output int param, output int size, output int source,
                                       output int address, output int req_cycle, output int flags, output int words, output bit [511:0] data,
                                       output bit [63:0] mask, output longint err, output bit [319:0] text);
  import "DPI-C" function void pk_need(int bus, output int words, output int delays);
  import "DPI-C" function void pk_give_ready(int bus, longint word);
  import "DPI-C" function void pk_give_delay(int bus, int delay);
  import "DPI-C" function void pk_fill_from_table(int bus);
  import "DPI-C" function void pk_run(int limit, bit drain);
  import "DPI-C" function int  pk_pull(output int bus, output int what, output int addr, output longint data);
  import "DPI-C" function int  pk_limit();
  import "DPI-C" function bit  pk_draining();
  import "DPI-C" function void pk_uvm_time(longint ns);
  import "DPI-C" function void pk_trace_open(string file);
  import "DPI-C" function void pk_trace(int stub_done, int stub_code, input int open_n [130], input stats_t stats [130]);
  import "DPI-C" function void pk_trace_close();
  import "DPI-C" function int  pk_feed_open(string file);
  import "DPI-C" function int  pk_feed(output int cycle, output int stub_done, output int stub_code, output int open_n [130], output stats_t stats [130]);
  import "DPI-C" function void pk_report(int cycles);
endpackage
