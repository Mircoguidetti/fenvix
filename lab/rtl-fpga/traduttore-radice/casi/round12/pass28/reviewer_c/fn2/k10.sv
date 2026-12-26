module _g #(parameter N = 4)(input clk, input [3:0] i, input [3:0] d, output logic [N*4-1:0] o); for (genvar g = 0; g < N; g++) begin : b always_ff @(posedge clk) if (i == g) o[g*4 +: 4] <= d; end endmodule


module _r #(parameter N = 4)(input [N-1:0] a, output [N-1:0] o); for (genvar g = 0; g < N/2; g++) begin : b assign o[2*g +: 2] = a[2*g +: 2] + 1; end endmodule

module _s #(parameter N = 4)(input clk, input [N-1:0] a, output logic [N-1:0] o); always_ff @(posedge clk) for (int k = 0; k < N/4; k++) o[k*4 +: 4] <= a[k*4 +: 4] ^ {a[k*4 + 1], 3'd1}; endmodule

module _t #(parameter N = 4)(input [N-1:0] a, output [N-1:0] o); assign o[N-1 -: 2] = a[1:0]; assign o[N-3:0] = a[N-1:2]; endmodule

module _v #(parameter N = 4)(input [N-1:0] a, output [N-1:0] o); for (genvar g = 0; g < N; g++) begin : b if (g == N-1) assign o[g] = a[g]; else assign o[g] = a[g] ^ a[g+1]; end endmodule




module k10(input [3:0] i, input v, output [15:0] o); function automatic logic [7:0] put(input logic [3:0] i, input logic v); logic [7:0] r; r = 0; if (i < 8) r[i] = v; return r; endfunction assign o = put(i, v); endmodule
