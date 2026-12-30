module p06(input clk, input [63:0] a, output logic [63:0] y, output logic [2:0] n); // byte compress by popcount with nested ternaries, functions called with slices
function automatic logic [3:0] pc(input logic [7:0] x); pc = 4'(x[0]) + 4'(x[1]) + 4'(x[2]) + 4'(x[3]) + 4'(x[4]) + 4'(x[5]) + 4'(x[6]) + 4'(x[7]); endfunction
always_ff @(posedge clk) begin for (int i = 0; i < 8; i++) y[8*i +: 8] <= {4'h0, pc(a[8*i +: 8])}; n <= pc({|a[63:56], |a[55:48], |a[47:40], |a[39:32], |a[31:24], |a[23:16], |a[15:8], |a[7:0]}) ; end endmodule
