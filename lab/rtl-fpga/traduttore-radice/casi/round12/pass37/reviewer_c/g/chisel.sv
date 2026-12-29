`ifndef RANDOMIZE
 `define RANDOMIZE
`endif
module ram_4x72(input [1:0] R0_addr, input R0_en, R0_clk, output [71:0] R0_data, input [1:0] W0_addr, input W0_en, W0_clk, input [71:0] W0_data);
  reg [71:0] Memory[0:3];
  always @(posedge W0_clk) begin if (W0_en & 1'h1) Memory[W0_addr] <= W0_data; end
  assign R0_data = R0_en ? Memory[R0_addr] : 72'bx;
endmodule
module Queue4(input clock, reset, output io_enq_ready, input io_enq_valid, input [63:0] io_enq_bits_data, input [7:0] io_enq_bits_mask, input io_deq_ready, output io_deq_valid, output [63:0] io_deq_bits_data, output [7:0] io_deq_bits_mask);
  wire [71:0] _ram_ext_R0_data; reg [1:0] wrap; reg [1:0] wrap_1; reg maybe_full;
  wire ptr_match = wrap == wrap_1; wire empty = ptr_match & ~maybe_full; wire full = ptr_match & maybe_full; wire do_enq = ~full & io_enq_valid; wire do_deq = io_deq_ready & ~empty;
  always @(posedge clock) begin if (reset) begin wrap <= 2'h0; wrap_1 <= 2'h0; maybe_full <= 1'h0; end else begin if (do_enq) wrap <= wrap + 2'h1; if (do_deq) wrap_1 <= wrap_1 + 2'h1; if (~(do_enq == do_deq)) maybe_full <= do_enq; end end
  ram_4x72 ram_ext (.R0_addr(wrap_1), .R0_en(1'h1), .R0_clk(clock), .R0_data(_ram_ext_R0_data), .W0_addr(wrap), .W0_en(do_enq), .W0_clk(clock), .W0_data({io_enq_bits_mask, io_enq_bits_data}));
  assign io_enq_ready = ~full; assign io_deq_valid = ~empty; assign io_deq_bits_data = _ram_ext_R0_data[63:0]; assign io_deq_bits_mask = _ram_ext_R0_data[71:64];
endmodule
module PEc(input clock, input [31:0] io_in_a, input [19:0] io_in_b, io_in_d, output [31:0] io_out_a, output [19:0] io_out_b, io_out_c, input io_in_control_dataflow, io_in_control_propagate, input [4:0] io_in_control_shift, input io_in_valid);
  reg [31:0] c1, c2; reg last_s; reg [31:0] _GEN; wire flip = last_s != io_in_control_propagate; wire [4:0] shift_offset = flip ? io_in_control_shift : 5'h0;
  wire [31:0] _T = $signed($signed(c1) >>> shift_offset); wire _pz = |(shift_offset) & (|({c1 >> (shift_offset - 5'h1)} & 32'h1)); wire [31:0] _r = _T + {31'h0, _pz};
  wire [7:0] _c = $signed(_r) > 32'sh7F ? 8'h7F : $signed(_r) < -32'sh80 ? 8'h80 : _r[7:0];
  always @(posedge clock) if (io_in_valid) begin last_s <= io_in_control_propagate; if (io_in_control_dataflow & io_in_control_propagate) begin c1 <= {{12{io_in_d[19]}}, io_in_d}; end else if (io_in_control_dataflow) c2 <= {{24{io_in_d[7]}}, io_in_d[7:0]}; else c2 <= $signed(c2) + $signed({{16{io_in_a[15]}}, io_in_a[15:0]} * {{24{io_in_b[7]}}, io_in_b[7:0]}); end
  assign io_out_a = io_in_a; assign io_out_b = io_in_control_dataflow ? 20'($signed(io_in_b) + $signed({{4{_c[7]}},_c} * io_in_a[11:0])) : io_in_b; assign io_out_c = {{12{_c[7]}}, _c};
endmodule
module chi(input clock, reset, input v, r, input [63:0] d, input [7:0] m, output rdy, vld, output [19:0] b, c, output [31:0] a); wire [63:0] q; wire [7:0] qm; Queue4 u(.clock(clock), .reset(reset), .io_enq_ready(rdy), .io_enq_valid(v), .io_enq_bits_data(d), .io_enq_bits_mask(m), .io_deq_ready(r), .io_deq_valid(vld), .io_deq_bits_data(q), .io_deq_bits_mask(qm)); PEc p(.clock(clock), .io_in_a(q[31:0]), .io_in_b(q[51:32]), .io_in_d(q[63:44]), .io_out_a(a), .io_out_b(b), .io_out_c(c), .io_in_control_dataflow(qm[0]), .io_in_control_propagate(qm[1]), .io_in_control_shift(qm[6:2]), .io_in_valid(vld)); endmodule
