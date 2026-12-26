class acc #(int W = 8); static function automatic logic [15:0] put(input logic [3:0] i, input logic v); logic [W-1:0] r; r = 0; if (i < W) r[i] = v; return r; endfunction endclass
module h1(input clk, input [3:0] i, input v, output [15:0] o, p); assign o = acc#(8)::put(i, v); assign p = acc#(12)::put(i, v); endmodule
module _g #(parameter N = 4)(input clk, input [3:0] i, input [3:0] d, output logic [N*4-1:0] o); for (genvar g = 0; g < N; g++) begin : b always_ff @(posedge clk) if (i == g) o[g*4 +: 4] <= d; else if (i > g) o[g*4 + 3] <= d[0]; end endmodule
module h2(input clk, input [3:0] i, d, output [15:0] o, output [27:0] p); _g u(clk, i, d, o); _g #(7) w(clk, i, d, p); endmodule
interface ifc #(parameter N = 4)(input clk); logic [N-1:0] q; logic [3:0] i; task automatic wr(input logic v); if (i < N) q[i] <= v; endtask always_ff @(posedge clk) wr(i[0]); endinterface
module h3(input clk, input [3:0] i, output [15:0] o); ifc #(5) a(clk); ifc #(11) b(clk); assign a.i = i; assign b.i = ~i; assign o = {b.q, a.q}; endmodule
module _h(input clk, input [3:0] i, d); logic [3:0] m [5]; always_ff @(posedge clk) if (i < 5) m[i] <= d; endmodule
module h4(input clk, input [3:0] i, d, output [3:0] o); _h u(clk, i, d); assign o = u.m[2] ^ u.m[4]; always_ff @(posedge clk) if (i >= 5 && i < 10) u.m[i - 5] <= ~d; endmodule
module h5(input clk, input [3:0] i, d, output logic [3:0] o [5]); always_ff @(posedge clk) case (i) 0, 1, 2: o[i] <= d; 3, 4: o[i] <= ~d; default: o[i % 5] <= 0; endcase endmodule
module h6(input clk, input [3:0] i, d, output logic [9:0] o); always_ff @(posedge clk) unique case (1'b1) (i < 5): o[i] <= d[0]; (i >= 5 && i < 10): o[i] <= d[1]; default: o[9] <= 1; endcase endmodule
module h7(input clk, input [3:0] i, d, output logic [9:0] o); logic ok; always_comb ok = i < 10; always_ff @(posedge clk) if (ok) o[i] <= d[0]; endmodule
module h8(input clk, input [3:0] i, d, output logic [9:0] o); wire [3:0] j = i < 10 ? i : 9; always_ff @(posedge clk) o[j] <= d[0]; endmodule
module h9(input clk, input [3:0] i, d, output logic [9:0] o); always_ff @(posedge clk) begin if (i >= 10) o <= 0; else o[i] <= d[0]; end endmodule
module h10(input clk, input [3:0] i, d, output logic [9:0] o); always_ff @(posedge clk) begin : bl if (i >= 10) disable bl; o[i] <= d[0]; end endmodule
module h11(input clk, input [3:0] i, d, output logic [9:0] o); function automatic void w(input logic [3:0] k); if (k >= 10) return; o[k] = d[0]; endfunction always_ff @(posedge clk) w(i); endmodule
