module ni(input clk, input [7:0] d, output logic [7:0] q, output [7:0] c); /*verilator no_inline_module*/ always_ff @(posedge clk) q <= d; assign c = q + d; endmodule
module pm(input clk, input en, input [7:0] d, output logic [7:0] q); /*verilator public_module*/ logic l; always_latch if (!clk) l = en; wire g = clk & l; always_ff @(posedge g) q <= d; endmodule
module hb(input clk, input [7:0] d, output logic [7:0] q); /*verilator hier_block*/ always_ff @(posedge clk) q <= d; endmodule
module fi(input clk, input wr, rd, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:15] /*verilator split_var*/; logic [3:0] a = 0, b = 0; always_ff @(posedge clk) begin if (wr) begin m[a] <= d; a <= a + 1; end if (rd) b <= b + 1; end assign q = m[b]; endmodule
module t_m1(input clk, input [7:0] a, output [7:0] y, z); wire [7:0] q, c; ni u(clk, a, q, c); ni v(clk, c, y, z); endmodule
module t_m2(input clk, input [7:0] a, output [7:0] y, z); pm u(clk, a[0], a, y); pm v(clk, y[1], y, z); endmodule
module t_m3(input clk, input [7:0] a, output [7:0] y); hb u(clk, a, y); endmodule
module t_m4(input clk, input [8:0] a, input w, output [31:0] y); logic [8:0][7:0] p /*verilator split_var*/; assign p[0] = a[7:0]; for (genvar i = 0; i < 8; i++) always_ff @(posedge clk) p[i+1] <= p[i] + i; assign y = p[8:5]; endmodule
module t_m5(input clk, input [7:0] a, input [2:0] s, output logic [7:0] y); /*verilator public_flat_rw_on*/ logic [7:0] x; /*verilator public_off*/ always_ff @(posedge clk) x <= x ^ a; always_comb case (s) // synopsys full_case parallel_case
 0: y = x; 1: y = a; 2: y = 3; endcase endmodule
module t_m6(input clk, input [15:0] a, output logic [15:0] y); always_ff @(posedge clk) begin /*verilator unroll_disable*/ for (int i = 0; i < 16; i++) y[i] <= a[15-i] ^ y[i]; end endmodule
module t_m7(input clk, input [15:0] a, output logic [15:0] y); logic [15:0] q /*verilator forceable*/; always_ff @(posedge clk) q <= a; assign y = q; endmodule
module t_m8(input clk, input [15:0] a, output logic [15:0] y); logic [15:0] t /*verilator isolate_assignments*/; always_comb begin t = a; if (a[0]) t[3:0] = a[7:4]; y = t; t[15:8] = y[7:0]; end endmodule
module t_m9(input clk, input wr, rd, input [7:0] a, output [7:0] y); fi u(clk, wr, rd, a, y); endmodule
module t_m10(input clk, input [7:0] a, output [7:0] y); wire ck /*verilator clocker*/; assign ck = clk; logic [7:0] q; always_ff @(posedge ck) q <= a; assign y = q; endmodule
module t_m11(input clk, input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] x); /*verilator no_inline_task*/ f = x * 3 + 1; endfunction logic [7:0] q; always_ff @(posedge clk) q <= f(a ^ q); assign y = f(q); endmodule
module t_m12(input clk, input [2:0] a, input [31:0] d, output logic [7:0] y, z, w, v); `ifdef VERILATOR
 always_comb y = d[a*8 +: 8];
`else

 always_comb y = 0;
`endif
 assign z = 0; assign w = `__LINE__; localparam string S = "ab"; assign v = S == "ab"; endmodule
