module ni(input clk, input [7:0] d, output logic [7:0] q, output [7:0] c); /*verilator no_inline_module*/ always_ff @(posedge clk) q <= d; assign c = q + d; endmodule
module pm(input clk, input en, input [7:0] d, output logic [7:0] q); /*verilator public_module*/ logic l; always_latch if (!clk) l = en; wire g = clk & l; always_ff @(posedge g) q <= d; endmodule
module hb(input clk, input [7:0] d, output logic [7:0] q); /*verilator hier_block*/ always_ff @(posedge clk) q <= d; endmodule
module fi(input clk, input wr, rd, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:15] /*verilator split_var*/; logic [3:0] a = 0, b = 0; always_ff @(posedge clk) begin if (wr) begin m[a] <= d; a <= a + 1; end if (rd) b <= b + 1; end assign q = m[b]; endmodule
module t_m12(input clk, input [2:0] a, input [31:0] d, output logic [7:0] y, z, w, v); `ifdef VERILATOR
 always_comb y = d[a*8 +: 8];
`else

 always_comb y = 0;
`endif
 assign z = 0; assign w = `__LINE__; localparam string S = "ab"; assign v = S == "ab"; endmodule
