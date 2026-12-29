// Chisel 3 style emitted
module Queue(
  input         clock, input         reset,
  output        io_enq_ready, input         io_enq_valid, input  [63:0] io_enq_bits_data, input  [7:0]  io_enq_bits_strb, input         io_enq_bits_last,
  input         io_deq_ready, output        io_deq_valid, output [63:0] io_deq_bits_data, output [7:0]  io_deq_bits_strb, output        io_deq_bits_last);
`ifdef RANDOMIZE_MEM_INIT
  reg [63:0] _RAND_0;
`endif
  reg [63:0] ram_data [0:3];
  wire  ram_data_io_deq_bits_MPORT_en; wire [1:0] ram_data_io_deq_bits_MPORT_addr; wire [63:0] ram_data_io_deq_bits_MPORT_data;
  wire [63:0] ram_data_MPORT_data; wire [1:0] ram_data_MPORT_addr; wire  ram_data_MPORT_mask; wire  ram_data_MPORT_en;
  reg [7:0] ram_strb [0:3]; reg  ram_last [0:3];
  reg [1:0] enq_ptr_value; reg [1:0] deq_ptr_value; reg  maybe_full;
  wire  ptr_match = enq_ptr_value == deq_ptr_value;
  wire  empty = ptr_match & ~maybe_full;
  wire  full = ptr_match & maybe_full;
  wire  do_enq = io_enq_ready & io_enq_valid;
  wire  do_deq = io_deq_ready & io_deq_valid;
  wire [1:0] _value_T_1 = enq_ptr_value + 2'h1;
  wire [1:0] _value_T_3 = deq_ptr_value + 2'h1;
  assign ram_data_io_deq_bits_MPORT_en = 1'h1; assign ram_data_io_deq_bits_MPORT_addr = deq_ptr_value;
  assign ram_data_io_deq_bits_MPORT_data = ram_data[ram_data_io_deq_bits_MPORT_addr];
  assign ram_data_MPORT_data = io_enq_bits_data; assign ram_data_MPORT_addr = enq_ptr_value; assign ram_data_MPORT_mask = 1'h1; assign ram_data_MPORT_en = io_enq_ready & io_enq_valid;
  assign io_enq_ready = ~full; assign io_deq_valid = ~empty;
  assign io_deq_bits_data = ram_data_io_deq_bits_MPORT_data; assign io_deq_bits_strb = ram_strb[deq_ptr_value]; assign io_deq_bits_last = ram_last[deq_ptr_value];
  always @(posedge clock) begin
    if (ram_data_MPORT_en & ram_data_MPORT_mask) begin ram_data[ram_data_MPORT_addr] <= ram_data_MPORT_data; end
    if (do_enq) begin ram_strb[enq_ptr_value] <= io_enq_bits_strb; ram_last[enq_ptr_value] <= io_enq_bits_last; end
    if (reset) begin enq_ptr_value <= 2'h0; end else if (do_enq) begin enq_ptr_value <= _value_T_1; end
    if (reset) begin deq_ptr_value <= 2'h0; end else if (do_deq) begin deq_ptr_value <= _value_T_3; end
    if (reset) begin maybe_full <= 1'h0; end else if (do_enq != do_deq) begin maybe_full <= do_enq; end
  end
`ifndef SYNTHESIS
initial begin
  `ifdef RANDOMIZE
    #0.002 begin end
  `endif
end
`endif
endmodule
module MacUnit(input clock, input reset, input [7:0] io_in_a, input [7:0] io_in_b, input [31:0] io_in_c, input io_prop, input [1:0] io_shift, output [19:0] io_out_a, output reg [31:0] c1);
  reg [31:0] c2;
  wire [31:0] _io_out_a_point_five_T_5 = $signed(c1) >>> (io_shift - 2'h1);
  wire  io_out_a_point_five = io_shift == 2'h0 ? 1'h0 : _io_out_a_point_five_T_5[0];
  wire [3:0] _GEN_0 = {{2'd0}, io_shift};
  wire [31:0] _T_1 = $signed(c1) >>> _GEN_0;
  wire [1:0] _T_2 = {1'b0,$signed(io_out_a_point_five)};
  wire [31:0] _GEN_2 = {{30{_T_2[1]}},_T_2};
  wire [32:0] _T_3 = $signed(_T_1) + $signed(_GEN_2);
  wire [31:0] _T_4 = _T_3[31:0];
  wire  sat_hi = $signed(_T_4) > 32'sh7ffff; wire sat_lo = $signed(_T_4) < -32'sh80000;
  wire [31:0] _T_7 = sat_lo ? $signed(-32'sh80000) : $signed(_T_4);
  wire [31:0] _T_8 = sat_hi ? $signed(32'sh7ffff) : $signed(_T_7);
  assign io_out_a = _T_8[19:0];
  wire [15:0] _c1_T = $signed(io_in_a) * $signed(io_in_b);
  wire [31:0] _GEN_3 = {{16{_c1_T[15]}},_c1_T};
  always @(posedge clock)
    if (reset) begin c1 <= 32'sh0; c2 <= 32'sh0; end
    else if (io_prop) begin c1 <= $signed(c1) + $signed(_GEN_3); c2 <= io_in_c; end
    else begin c2 <= $signed(c2) + $signed(_GEN_3); c1 <= io_in_c; end
endmodule
module b3(input clock, input reset, input ev, input [63:0] ed, input [7:0] es, input el, output er, input dr, output dv, output [63:0] dd, output [7:0] ds, output dl, output [159:0] acc, input [1:0] sh, input [3:0] sel, output [31:0] pick);
  Queue q(.clock(clock), .reset(reset), .io_enq_ready(er), .io_enq_valid(ev), .io_enq_bits_data(ed), .io_enq_bits_strb(es), .io_enq_bits_last(el), .io_deq_ready(dr), .io_deq_valid(dv), .io_deq_bits_data(dd), .io_deq_bits_strb(ds), .io_deq_bits_last(dl));
  wire [31:0] c [0:7];
  genvar i;
  generate for (i=0;i<8;i=i+1) begin : m
    MacUnit u(.clock(clock), .reset(reset), .io_in_a(dd[8*i+:8]), .io_in_b({ds}), .io_in_c({24'd0,dd[8*i+:8]}), .io_prop(ds[i]&dv), .io_shift(sh), .io_out_a(acc[20*i+:20]), .c1(c[i]));
  end endgenerate
  wire [31:0] _GEN_1 = 3'h1 == sel[2:0] ? c[1] : c[0];
  wire [31:0] _GEN_2 = 3'h2 == sel[2:0] ? c[2] : _GEN_1;
  wire [31:0] _GEN_3 = 3'h3 == sel[2:0] ? c[3] : _GEN_2;
  wire [31:0] _GEN_4 = 3'h4 == sel[2:0] ? c[4] : _GEN_3;
  assign pick = sel[3] ? _GEN_4 : c[sel[2:0]];
endmodule
