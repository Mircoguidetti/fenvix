`define RANDOM $random
module ram_64x24(input [5:0] R0_addr, input R0_en, R0_clk, output [23:0] R0_data, input [5:0] W0_addr, input W0_en, W0_clk, input [23:0] W0_data, input [2:0] W0_mask);
 reg [23:0] Memory[0:63]; reg _R0_en_d0; reg [5:0] _R0_addr_d0;
 always @(posedge R0_clk) begin _R0_en_d0 <= R0_en; _R0_addr_d0 <= R0_addr; end
 always @(posedge W0_clk) begin if (W0_en & W0_mask[0]) Memory[W0_addr][32'h0 +: 8] <= W0_data[7:0]; if (W0_en & W0_mask[1]) Memory[W0_addr][32'h8 +: 8] <= W0_data[15:8]; if (W0_en & W0_mask[2]) Memory[W0_addr][32'h10 +: 8] <= W0_data[23:16]; end
 assign R0_data = _R0_en_d0 ? Memory[_R0_addr_d0] : 24'bx;
endmodule
module c01(input clock, reset, input io_in_valid, output io_in_ready, input [23:0] io_in_bits_d, input [2:0] io_in_bits_m, input io_flush, input io_out_ready, output io_out_valid, output [23:0] io_out_bits, output [6:0] io_cnt);
 reg [5:0] enq_ptr_value, deq_ptr_value; reg maybe_full; wire ptr_match = enq_ptr_value == deq_ptr_value; wire empty = ptr_match & ~maybe_full; wire full = ptr_match & maybe_full;
 wire do_enq = ~full & io_in_valid; wire io_out_valid_0 = ~empty; wire do_deq = io_out_ready & io_out_valid_0; wire [5:0] _nx = deq_ptr_value + 6'h1;
 always @(posedge clock) if (reset) begin enq_ptr_value <= 6'h0; deq_ptr_value <= 6'h0; maybe_full <= 1'h0; end else begin
  if (io_flush) begin enq_ptr_value <= 6'h0; deq_ptr_value <= 6'h0; end else begin if (do_enq) enq_ptr_value <= enq_ptr_value + 6'h1; if (do_deq) deq_ptr_value <= _nx; end
  maybe_full <= ~io_flush & (do_enq == do_deq ? maybe_full : do_enq); end
 ram_64x24 ram(.R0_addr(do_deq ? ((&deq_ptr_value) ? 6'h0 : _nx) : deq_ptr_value), .R0_en(1'h1), .R0_clk(clock), .R0_data(io_out_bits), .W0_addr(enq_ptr_value), .W0_en(do_enq), .W0_clk(clock), .W0_data(io_in_bits_d), .W0_mask(io_in_bits_m));
 assign io_in_ready=~full; assign io_out_valid=io_out_valid_0; assign io_cnt = {maybe_full & ptr_match, enq_ptr_value - deq_ptr_value};
endmodule
