// pk_logic with its inputs in registers that sum_test.cpp writes from outside, by name.
module sum_top (input logic clock);
  `include "tiles.svh"
  logic        reset, draining, ack;
  logic [7:0]  agents;
  logic [31:0] limit, cycle;
  logic        mem_a_valid, mem_a_corrupt, mem_d_ready, mmio_a_valid, mmio_a_corrupt, mmio_d_ready, mem_a_ready, mem_d_valid, mmio_a_ready, mmio_d_valid, stop, idle, stub_done;
  logic [2:0]  mem_a_opcode, mem_a_param, mem_a_size, mmio_a_opcode, mmio_a_param, mmio_a_size, mem_d_opcode, mem_d_size, mmio_d_opcode, mmio_d_size;
  logic [3:0]  mem_a_source, mmio_a_source, mem_d_source, mmio_d_source;
  logic [31:0] mem_a_address, mmio_a_address, stub_code;
  logic [7:0]  mem_a_mask, mmio_a_mask;
  logic [63:0] mem_a_data, mmio_a_data, mem_d_data, hr_data;
  logic [95:0] hr_head;
  pk_logic u_logic (
    `include "logic_connect.svh"
    .cores(8'(`NTILES)), .max_open(32'h7fffffff), .window(32'h7fffffff), .hw_we(1'b0), .hw_mmio(1'b0), .hw_what(2'd0), .hw_addr(14'd0), .hw_data(64'd0), .hr_agent(8'd0), .hr_addr(10'd0), .*);
endmodule
