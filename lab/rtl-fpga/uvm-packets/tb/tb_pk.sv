// Top of the packet bench. The chip is FnxTop: the real one, or the replay of its recorded outputs (tb/gen_replay.py).
//   PK_BASE  only the chip and the clock: what every bench is compared with
//   PK_LOGIC chip and synthesizable half, records thrown away: gives L
//   PK_BOTH  packets or today's bench on the same chip, chosen at run time (+PACKETS=1): the connections of today's bench are those of
//            uvm-reference-bench/uvm/tb.sv. Without PK_BOTH only the packets.
// NTILES cores in the chip, PK_TILES cores with a transactor.
`timescale 1ns/1ps
module tb;
  import bench_types::*;
`ifndef PK_BASE
  import pk_sim::*;
`endif
  bit clock;
  always #5 clock = ~clock;
  logic reset = 1;
  initial begin repeat (20) @(posedge clock); #1 reset = 0; end
  wire tile_tl_t tile_tl [`NTILES];

  wire        mem_a_valid, mem_a_corrupt, mem_d_ready, mmio_a_valid, mmio_a_corrupt, mmio_d_ready;
  wire [2:0]  mem_a_opcode, mem_a_param, mem_a_size, mmio_a_opcode, mmio_a_param, mmio_a_size;
  wire [3:0]  mem_a_source, mmio_a_source;
  wire [31:0] mem_a_address, mmio_a_address;
  wire [7:0]  mem_a_mask, mmio_a_mask;
  wire [63:0] mem_a_data, mmio_a_data;
  wire        mem_a_ready, mem_d_valid, mmio_a_ready, mmio_d_valid;
  wire [2:0]  mem_d_opcode, mem_d_size, mmio_d_opcode, mmio_d_size;
  wire [3:0]  mem_d_source, mmio_d_source;
  wire [63:0] mem_d_data;
  assign mmio_a_address[31] = 1'b0;

  FnxTop dut (
    `include "tiles_connect.svh"
    .clock(clock), .reset(reset),
    .mem_tl_0_a_ready(mem_a_ready), .mem_tl_0_a_valid(mem_a_valid), .mem_tl_0_a_bits_opcode(mem_a_opcode),
    .mem_tl_0_a_bits_param(mem_a_param), .mem_tl_0_a_bits_size(mem_a_size), .mem_tl_0_a_bits_source(mem_a_source),
    .mem_tl_0_a_bits_address(mem_a_address), .mem_tl_0_a_bits_mask(mem_a_mask), .mem_tl_0_a_bits_data(mem_a_data),
    .mem_tl_0_a_bits_corrupt(mem_a_corrupt),
    .mem_tl_0_d_ready(mem_d_ready), .mem_tl_0_d_valid(mem_d_valid), .mem_tl_0_d_bits_opcode(mem_d_opcode),
    .mem_tl_0_d_bits_param(2'b0), .mem_tl_0_d_bits_size(mem_d_size), .mem_tl_0_d_bits_source(mem_d_source),
    .mem_tl_0_d_bits_sink(1'b0), .mem_tl_0_d_bits_denied(1'b0), .mem_tl_0_d_bits_data(mem_d_data), .mem_tl_0_d_bits_corrupt(1'b0),
    .mmio_tl_0_a_ready(mmio_a_ready), .mmio_tl_0_a_valid(mmio_a_valid), .mmio_tl_0_a_bits_opcode(mmio_a_opcode),
    .mmio_tl_0_a_bits_param(mmio_a_param), .mmio_tl_0_a_bits_size(mmio_a_size), .mmio_tl_0_a_bits_source(mmio_a_source),
    .mmio_tl_0_a_bits_address(mmio_a_address[30:0]), .mmio_tl_0_a_bits_mask(mmio_a_mask), .mmio_tl_0_a_bits_data(mmio_a_data),
    .mmio_tl_0_a_bits_corrupt(mmio_a_corrupt),
    .mmio_tl_0_d_ready(mmio_d_ready), .mmio_tl_0_d_valid(mmio_d_valid), .mmio_tl_0_d_bits_opcode(mmio_d_opcode),
    .mmio_tl_0_d_bits_param(2'b0), .mmio_tl_0_d_bits_size(mmio_d_size), .mmio_tl_0_d_bits_source(mmio_d_source),
    .mmio_tl_0_d_bits_sink(1'b0), .mmio_tl_0_d_bits_denied(1'b0), .mmio_tl_0_d_bits_data(64'b0), .mmio_tl_0_d_bits_corrupt(1'b0));

`ifndef PK_BASE
  // ---- the synthesizable half
  int          agents = 0, max_open = 100000, window = 50000;
  bit          packets = 1;
  `ifdef PK_LOGIC
  bit          alone = 1;                   // no UVM: the records are thrown away
  `else
  bit          alone = 0;                   // +NO_UVM=1: UVM is in the program but is not started, for the measurement
  `endif
  logic        ack = 0, draining = 0;
  logic [31:0] limit = 0, l_cycle, l_code;
  wire         stop, idle, l_done;
  wire         p_mem_a_ready, p_mem_d_valid, p_mmio_a_ready, p_mmio_d_valid;
  wire [2:0]   p_mem_d_opcode, p_mem_d_size, p_mmio_d_opcode, p_mmio_d_size;
  wire [3:0]   p_mem_d_source, p_mmio_d_source;
  wire [63:0]  p_mem_d_data;
  initial begin
    void'($value$plusargs("AGENTS=%d", agents));
    void'($value$plusargs("MAX_OPEN=%d", max_open));
    void'($value$plusargs("WINDOW=%d", window));
    void'($value$plusargs("NO_UVM=%d", alone));
  `ifdef PK_BOTH
    void'($value$plusargs("PACKETS=%d", packets));
  `endif
  end
  logic        hw_we = 0, hw_mmio = 0;  logic [1:0] hw_what = 0;  logic [13:0] hw_addr = 0;  logic [63:0] hw_data = 0;
  logic [7:0]  hr_agent = 0;  logic [9:0] hr_addr = 0;  wire [63:0] hr_data;  wire [95:0] hr_head;
  pk_logic u_logic (
    `include "logic_connect.svh"
    .clock, .reset(reset | ~packets), .agents(packets ? agents[7:0] : 8'd0), .cores(8'(`NTILES)), .max_open, .window, .limit, .draining, .ack,
    .mem_a_valid, .mem_a_corrupt, .mem_d_ready, .mmio_a_valid, .mmio_a_corrupt, .mmio_d_ready,
    .mem_a_opcode, .mem_a_param, .mem_a_size, .mmio_a_opcode, .mmio_a_param, .mmio_a_size, .mem_a_source, .mmio_a_source,
    .mem_a_address, .mmio_a_address, .mem_a_mask, .mmio_a_mask, .mem_a_data, .mmio_a_data,
    .mem_a_ready(p_mem_a_ready), .mem_d_valid(p_mem_d_valid), .mmio_a_ready(p_mmio_a_ready), .mmio_d_valid(p_mmio_d_valid),
    .mem_d_opcode(p_mem_d_opcode), .mem_d_size(p_mem_d_size), .mmio_d_opcode(p_mmio_d_opcode), .mmio_d_size(p_mmio_d_size),
    .mem_d_source(p_mem_d_source), .mmio_d_source(p_mmio_d_source), .mem_d_data(p_mem_d_data),
    .stop, .idle, .stub_done(l_done), .cycle(l_cycle), .stub_code(l_code),
    .hw_we, .hw_mmio, .hw_what, .hw_addr, .hw_data, .hr_agent, .hr_addr, .hr_data, .hr_head);

  // ---- the host at a stop: all its work is between two clock edges, as if the chip were waiting.
  // The program goes into the memory before the first cycle.
  bit [63:0] image [8192];
  bit        tracing = 0;                   // +TRACE=FILE: the packets, for tb/tb_uvm.sv
  initial begin
    string file;
    if ($value$plusargs("PROGRAM=%s", file)) $readmemh(file, image);
    for (int i = 0; i < 2048; i++) begin
      u_logic.u_mem.b0.u_ram.ram[i] = i < 1024 ? image[8*i]   : 0;  u_logic.u_mem.b1.u_ram.ram[i] = i < 1024 ? image[8*i+1] : 0;
      u_logic.u_mem.b2.u_ram.ram[i] = i < 1024 ? image[8*i+2] : 0;  u_logic.u_mem.b3.u_ram.ram[i] = i < 1024 ? image[8*i+3] : 0;
      u_logic.u_mem.b4.u_ram.ram[i] = i < 1024 ? image[8*i+4] : 0;  u_logic.u_mem.b5.u_ram.ram[i] = i < 1024 ? image[8*i+5] : 0;
      u_logic.u_mem.b6.u_ram.ram[i] = i < 1024 ? image[8*i+6] : 0;  u_logic.u_mem.b7.u_ram.ram[i] = i < 1024 ? image[8*i+7] : 0;
    end
    if ($value$plusargs("STIM=%s", file) && packets && pk_table(file) == 0) begin $display("BAD STIM TABLE %s", file); $finish; end
    if (alone) begin pk_fill_from_table(0); pk_fill_from_table(1); pk_run(32'h7fffffff, 0); end
    if ($value$plusargs("TRACE=%s", file)) begin tracing = 1; pk_trace_open(file); end
    #2 if (packets) pull();
  end
  function automatic void pull();
    int bus, what, addr;  longint data;
    while (pk_pull(bus, what, addr, data) != 0)
      case ({bus[0], what[0]})
        2'b00: u_logic.u_mem.ready_bits[addr[5:0]]  <= data;
        2'b01: u_logic.u_mem.delay[addr[5:0]]       <= data[15:0];
        2'b10: u_logic.u_mmio.ready_bits[addr[5:0]] <= data;
        2'b11: u_logic.u_mmio.delay[addr[5:0]]      <= data[15:0];
      endcase
    limit = pk_limit(); draining = pk_draining();
  endfunction
  always @(negedge clock) begin
    longint t;
    ack = 0;
    if (stop && packets && !reset) begin
      pk_sim::cycle = l_cycle - 1;
      pk_sim::stub_done = l_done; pk_sim::stub_code = l_code;
      t = pk_clock();                       // all that follows is work of the host: reading the rings, UVM, writing the tables
      pk_stop_begins(int'(pk_sim::cycle));
      pk_sim::push = ~pk_sim::push;         // the taps push in this instant
      #1;
      if (tracing) pk_trace(int'(l_done), int'(l_code), pk_sim::open_n, pk_sim::stats);
      -> pk_sim::ready;                     // UVM works in this instant
      if (alone) begin pk_fill_from_table(0); pk_fill_from_table(1); end
      #1 pull();
      pk_uvm_time(pk_clock() - t);
      ack = 1;
    end
  end
  final begin
    if (packets) pk_report(int'(l_cycle));
    if (tracing) pk_trace_close();
  end
`endif

`ifdef PK_BASE
  assign {mem_a_ready, mem_d_valid, mmio_a_ready, mmio_d_valid} = '0;
`elsif PK_BOTH
  // ---- today's bench on the same chip: interfaces and plain mmio logic as in uvm-reference-bench/uvm/tb.sv
  import uvm_pkg::*;
  import bench_pkg::*;
  import pk_pkg::*;
  bench_if    bif (clock);
  tl_slave_if mem (clock);
  tl_slave_if mmio (clock);
  always @(reset) bif.reset = reset;
  assign mem.a_valid = mem_a_valid;     assign mem.a_corrupt = mem_a_corrupt;  assign mem.a_opcode = mem_a_opcode;  assign mem.a_param = mem_a_param;
  assign mem.a_size = mem_a_size;       assign mem.a_source = mem_a_source;    assign mem.a_address = mem_a_address; assign mem.a_mask = mem_a_mask;
  assign mem.a_data = mem_a_data;       assign mem.d_ready = mem_d_ready;
  assign mmio.a_valid = mmio_a_valid;   assign mmio.a_corrupt = mmio_a_corrupt; assign mmio.a_opcode = mmio_a_opcode; assign mmio.a_param = mmio_a_param;
  assign mmio.a_size = mmio_a_size;     assign mmio.a_source = mmio_a_source;   assign mmio.a_address = mmio_a_address; assign mmio.a_mask = mmio_a_mask;
  assign mmio.a_data = mmio_a_data;     assign mmio.d_ready = mmio_d_ready;
  logic        s_busy = 0;
  logic [2:0]  s_op, s_size;
  logic [3:0]  s_source;
  always @(posedge clock)
    if (bif.reset) s_busy <= 0;
    else if (bif.use_stub) begin
      if (s_busy && mmio.d_ready) s_busy <= 0;
      if (!s_busy && mmio.a_valid) begin
        s_busy <= 1; s_op <= mmio.a_opcode; s_size <= mmio.a_size; s_source <= mmio.a_source;
        if (mmio.a_opcode < 3'd2) begin
          bif.stub_result <= 1;
          if (mmio.a_address == MMIO_BASE) begin bif.stub_done <= 1; bif.stub_code <= mmio.a_data[31:0]; end
        end
      end
    end
  assign mem_a_ready   = packets ? p_mem_a_ready   : mem.a_ready;
  assign mem_d_valid   = packets ? p_mem_d_valid   : mem.d_valid;
  assign mem_d_opcode  = packets ? p_mem_d_opcode  : mem.d_opcode;
  assign mem_d_size    = packets ? p_mem_d_size    : mem.d_size;
  assign mem_d_source  = packets ? p_mem_d_source  : mem.d_source;
  assign mem_d_data    = packets ? p_mem_d_data    : mem.d_data;
  assign mmio_a_ready  = packets ? p_mmio_a_ready  : bif.use_stub ? !s_busy : mmio.a_ready;
  assign mmio_d_valid  = packets ? p_mmio_d_valid  : bif.use_stub ? s_busy  : mmio.d_valid;
  assign mmio_d_opcode = packets ? p_mmio_d_opcode : bif.use_stub ? {2'b0, s_op == 3'd4} : mmio.d_opcode;
  assign mmio_d_size   = packets ? p_mmio_d_size   : bif.use_stub ? s_size : mmio.d_size;
  assign mmio_d_source = packets ? p_mmio_d_source : bif.use_stub ? s_source : mmio.d_source;
  for (genvar k = 0; k < `NTILES; k++) begin : g_tile
    tile_if vif (clock);
    assign vif.tl = tile_tl[k];
    initial uvm_config_db#(virtual tile_if)::set(uvm_root::get(), "*", $sformatf("tile%0d", k), vif);
  end
`else
  assign mem_a_ready = p_mem_a_ready;     assign mem_d_valid = p_mem_d_valid;     assign mem_d_opcode = p_mem_d_opcode;
  assign mem_d_size = p_mem_d_size;       assign mem_d_source = p_mem_d_source;   assign mem_d_data = p_mem_d_data;
  assign mmio_a_ready = p_mmio_a_ready;   assign mmio_d_valid = p_mmio_d_valid;   assign mmio_d_opcode = p_mmio_d_opcode;
  assign mmio_d_size = p_mmio_d_size;     assign mmio_d_source = p_mmio_d_source;
  `ifndef PK_LOGIC
  import uvm_pkg::*;
  import bench_pkg::*;
  import pk_pkg::*;
  // The classes of today's bench want these interfaces, but nothing in UVM follows the clock of the chip: here they have none.
  bit         no_clock = 0;
  bench_if    bif (no_clock);
  always @(reset) bif.reset = reset;
  tl_slave_if mem (no_clock);
  `endif
`endif

`ifdef FAULTY_CHIP
  initial begin
    void'($value$plusargs("FAULT=%d", fnx_fault_pkg::sel));
    void'($value$plusargs("FAULT_NTH=%d", fnx_fault_pkg::nth));
  end
  final $display("FAULT %0d applied %0d times", fnx_fault_pkg::sel, fnx_fault_pkg::hits);
`endif

`ifdef PK_UVM
  initial begin
    no_name_check quiet = new();
    uvm_coreservice_t cs = uvm_coreservice_t::get();
    cs.set_component_visitor(quiet);
    #0;                                     // after the plusargs
    bif.use_stub = agents == 1 && !packets;
    uvm_config_db#(virtual bench_if)::set(uvm_root::get(), "*", "bif", bif);
    uvm_config_db#(virtual tl_slave_if)::set(uvm_root::get(), "uvm_test_top.env.mem*", "vif", mem);
  `ifdef PK_BOTH
    uvm_config_db#(virtual tl_slave_if)::set(uvm_root::get(), "uvm_test_top.env.mmio*", "vif", mmio);
  `else
    uvm_config_db#(virtual tl_slave_if)::set(uvm_root::get(), "uvm_test_top.env.mmio*", "vif", mem);
  `endif
    uvm_config_db#(int)::set(uvm_root::get(), "*", "ntiles", `NTILES);
    if (!alone) run_test(packets ? "pk_test" : "logged_test");
  end
`endif
endmodule
