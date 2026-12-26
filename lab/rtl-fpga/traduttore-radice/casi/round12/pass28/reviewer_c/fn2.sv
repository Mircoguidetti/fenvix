module _g #(parameter N = 4)(input clk, input [3:0] i, input [3:0] d, output logic [N*4-1:0] o); for (genvar g = 0; g < N; g++) begin : b always_ff @(posedge clk) if (i == g) o[g*4 +: 4] <= d; end endmodule
module k1(input clk, input [3:0] i, d, output [15:0] o, output [27:0] p); _g u(clk, i, d, o); _g #(7) w(clk, i, d, p); endmodule
module k2(input clk, input [3:0] i, d, output [15:0] o); _g u(clk, i, d, o); endmodule
module _r #(parameter N = 4)(input [N-1:0] a, output [N-1:0] o); for (genvar g = 0; g < N/2; g++) begin : b assign o[2*g +: 2] = a[2*g +: 2] + 1; end endmodule
module k3(input [15:0] a, output [15:0] o, output [5:0] p); _r #(16) u(a, o); _r #(6) w(a[5:0], p); endmodule
module _s #(parameter N = 4)(input clk, input [N-1:0] a, output logic [N-1:0] o); always_ff @(posedge clk) for (int k = 0; k < N/4; k++) o[k*4 +: 4] <= a[k*4 +: 4] ^ {a[k*4 + 1], 3'd1}; endmodule
module k4(input clk, input [15:0] a, output [15:0] o, output [7:0] p); _s #(16) u(clk, a, o); _s #(8) w(clk, a[7:0], p); endmodule
module _t #(parameter N = 4)(input [N-1:0] a, output [N-1:0] o); assign o[N-1 -: 2] = a[1:0]; assign o[N-3:0] = a[N-1:2]; endmodule
module k5(input [15:0] a, output [15:0] o, output [5:0] p); _t #(16) u(a, o); _t #(6) w(a[5:0], p); endmodule
module _v #(parameter N = 4)(input [N-1:0] a, output [N-1:0] o); for (genvar g = 0; g < N; g++) begin : b if (g == N-1) assign o[g] = a[g]; else assign o[g] = a[g] ^ a[g+1]; end endmodule
module k6(input [15:0] a, output [15:0] o, output [5:0] p); _v #(16) u(a, o); _v #(6) w(a[5:0], p); endmodule
module k7(input clk, input [3:0] i, d, output logic [9:0] o); function automatic void w(input logic [3:0] k); if (k >= 10) return; o[k] = d[0]; endfunction always_ff @(posedge clk) w(i); endmodule
module k8(input clk, input [3:0] i, d, output logic [9:0] o); function automatic void w(input logic [3:0] k); if (k < 10) o[k] = d[0]; endfunction always_ff @(posedge clk) w(i); endmodule
module k9(input clk, input [3:0] i, output logic [4:0] q); task automatic wr(input logic [3:0] i, input logic v); if (i < 5) q[i] <= v; endtask always_ff @(posedge clk) wr(i, i[0]); endmodule
module k10(input [3:0] i, input v, output [15:0] o); function automatic logic [7:0] put(input logic [3:0] i, input logic v); logic [7:0] r; r = 0; if (i < 8) r[i] = v; return r; endfunction assign o = put(i, v); endmodule
