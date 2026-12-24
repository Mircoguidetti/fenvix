// The synthesizable half of the packet bench: one pk_slave for each external bus, one pk_tile for each watched core.
// It runs by itself until 'stop' is 1; then the chip waits while the host reads the records and sends stalls and delays.
module pk_logic import bench_types::*; #(
  parameter int TILES = 0
) (
  input  logic        clock, reset,
  // set by the host before the first cycle
  input  logic [7:0]  agents,               // 1 memory, 2 also mmio, n also cores 0 to n-3
  input  logic [7:0]  cores,                // cores of the chip, watched or not
  input  logic [31:0] max_open, window,
  // set by the host at a stop
  input  logic [31:0] limit,                // stop after this cycle
  input  logic        draining,             // stop when nothing is open
  input  logic        ack,
  // the chip
  input  logic        mem_a_valid, mem_a_corrupt, mem_d_ready, mmio_a_valid, mmio_a_corrupt, mmio_d_ready,
  input  logic [2:0]  mem_a_opcode, mem_a_param, mem_a_size, mmio_a_opcode, mmio_a_param, mmio_a_size,
  input  logic [3:0]  mem_a_source, mmio_a_source,
  input  logic [31:0] mem_a_address, mmio_a_address,
  input  logic [7:0]  mem_a_mask, mmio_a_mask,
  input  logic [63:0] mem_a_data, mmio_a_data,
  output logic        mem_a_ready, mem_d_valid, mmio_a_ready, mmio_d_valid,
  output logic [2:0]  mem_d_opcode, mem_d_size, mmio_d_opcode, mmio_d_size,
  output logic [3:0]  mem_d_source, mmio_d_source,
  output logic [63:0] mem_d_data,
  //PORTS
  // host side
  output logic        stop, idle, stub_done,
  output logic [31:0] cycle, stub_code,
  input  logic        hw_we, hw_mmio,
  input  logic [1:0]  hw_what,
  input  logic [13:0] hw_addr,
  input  logic [63:0] hw_data,
  input  logic [7:0]  hr_agent,
  input  logic [9:0]  hr_addr,              // buses {event, slot, bank}, cores {ring, slot, beat}
  output logic [63:0] hr_data,
  output logic [95:0] hr_head
);
  localparam int HR = TILES + 2;
  logic [31:0] now = 32'd1;                 // today's bench reads its cycle number after the edge: the first edge is cycle 1
  always_ff @(posedge clock) now <= now + 32'd1;
  assign cycle = now;
  logic [HR-1:0] stops, busys;
  logic [HR:0] on;
  for (genvar i = 0; i <= HR; i++) begin : g_on
    localparam logic [7:0] I = i;
    assign on[i] = agents > I;
  end
  wire only_memory = agents == 8'd1;

  // mmio served by plain logic when there is only the memory agent (as in uvm-reference-bench/uvm/tb.sv)
  logic        s_busy, s_result;  logic [2:0] s_op, s_size;  logic [3:0] s_source;
  always_ff @(posedge clock)
    if (reset) begin s_busy <= 1'b0; s_result <= 1'b0; stub_done <= 1'b0; stub_code <= 32'd0; s_op <= 3'd0; s_size <= 3'd0; s_source <= 4'd0; end
    else if (only_memory) begin
      if (s_busy & mmio_d_ready) s_busy <= 1'b0;
      if (~s_busy & mmio_a_valid) begin
        s_busy <= 1'b1; s_op <= mmio_a_opcode; s_size <= mmio_a_size; s_source <= mmio_a_source;
        if (mmio_a_opcode < 3'd2) begin
          s_result <= 1'b1;
          if (mmio_a_address == MMIO_BASE) begin stub_done <= 1'b1; stub_code <= mmio_a_data[31:0]; end
        end
      end
    end

  // a result on mmio: that core, and the memory, may be quiet from now on (scoreboard.svh, write_mmio)
  logic         taken, taken_put, taken_full, mem_taken, mem_put, mem_full;
  logic  [31:0] taken_addr, mem_taken_addr;
  logic        ended, any_result;
  wire  [31:0] place = taken_addr - MMIO_BASE;
  wire         result = taken & taken_put & ~ended & taken_full & (place[2:0] == 3'd0) & (place[31:11] == 21'd0) & (place != 32'd0)
                      & ({1'b0, place[10:3]} <= {1'b0, cores} + 9'd1);         // one place for each core, then the total
  wire  [7:0]  who = place[10:3] - 8'd1;
  always_ff @(posedge clock)
    if (reset) begin ended <= 1'b0; any_result <= 1'b0; end
    else begin
      if (taken & taken_put & (place == 32'd0)) ended <= 1'b1;
      if (result) any_result <= 1'b1;
    end

  logic         m_a_ready, m_d_valid;  logic [2:0] m_d_opcode, m_d_size;  logic [3:0] m_d_source;
  logic  [71:0] mem_hr, mmio_hr;  logic [87:0] mem_hh, mmio_hh;  logic [37:0] mem_he, mmio_he;  logic [63:0] no_data;
  pk_slave #(.HAS_RAM(1)) u_mem (.clock, .reset, .on(on[0]), .id(8'd0), .a_valid(mem_a_valid), .a_corrupt(mem_a_corrupt), .d_ready(mem_d_ready),
    .a_opcode(mem_a_opcode), .a_param(mem_a_param), .a_size(mem_a_size), .a_source(mem_a_source), .a_address(mem_a_address),
    .a_mask(mem_a_mask), .a_data(mem_a_data), .a_ready(mem_a_ready), .d_valid(mem_d_valid), .d_opcode(mem_d_opcode), .d_size(mem_d_size),
    .d_source(mem_d_source), .d_data(mem_d_data), .cycle, .max_open, .window, .finished(any_result | s_result), .ack,
    .stop(stops[0]), .busy(busys[0]), .taken(mem_taken), .taken_put(mem_put), .taken_full(mem_full), .taken_addr(mem_taken_addr),
    .hw_we(hw_we & ~hw_mmio), .hw_what, .hw_addr, .hw_data, .hr_addr(hr_addr[8:0]), .hr_data(mem_hr), .hr_head(mem_hh), .hr_event(mem_he));
  pk_slave #(.HAS_RAM(0)) u_mmio (.clock, .reset, .on(on[1]), .id(8'd1), .a_valid(mmio_a_valid), .a_corrupt(mmio_a_corrupt), .d_ready(mmio_d_ready),
    .a_opcode(mmio_a_opcode), .a_param(mmio_a_param), .a_size(mmio_a_size), .a_source(mmio_a_source), .a_address(mmio_a_address),
    .a_mask(mmio_a_mask), .a_data(mmio_a_data), .a_ready(m_a_ready), .d_valid(m_d_valid), .d_opcode(m_d_opcode), .d_size(m_d_size),
    .d_source(m_d_source), .d_data(no_data), .cycle, .max_open, .window, .finished(1'b1), .ack,       // mmio is quiet until the end
    .stop(stops[1]), .busy(busys[1]), .taken, .taken_put, .taken_full, .taken_addr,
    .hw_we(hw_we & hw_mmio), .hw_what, .hw_addr, .hw_data, .hr_addr(hr_addr[8:0]), .hr_data(mmio_hr), .hr_head(mmio_hh), .hr_event(mmio_he));
  assign mmio_a_ready  = only_memory ? ~s_busy : m_a_ready;
  assign mmio_d_valid  = only_memory ? s_busy : m_d_valid;
  assign mmio_d_opcode = only_memory ? {2'b00, s_op == 3'd4} : m_d_opcode;
  assign mmio_d_size   = only_memory ? s_size : m_d_size;
  assign mmio_d_source = only_memory ? s_source : m_d_source;

  // the read port of the host goes through every agent: {data, head}
  wire [159:0] hr0 = hr_agent == 8'd0 ? {hr_addr[9] ? {26'd0, mem_he} : mem_hr[63:0], mem_hr[71:64], mem_hh}
               : hr_agent == 8'd1 ? {hr_addr[9] ? {26'd0, mmio_he} : mmio_hr[63:0], mmio_hr[71:64], mmio_hh} : 160'd0;
  //TILES (gen_logic.py writes one instance for each core here)
  assign {hr_data, hr_head} = hr_last;

  // stop: an agent asks, an mmio operation ended, the last useful cycle has passed, or the drain is over
  logic took_mmio, was_done;
  always_ff @(posedge clock) begin took_mmio <= taken & ~reset; was_done <= stub_done & ~reset; end
  assign idle = ~(|busys);
  assign stop = (|stops) | took_mmio | (stub_done & ~was_done) | (cycle > limit) | (draining & idle);
endmodule
