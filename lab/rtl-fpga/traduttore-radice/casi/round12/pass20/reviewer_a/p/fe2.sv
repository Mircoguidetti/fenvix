
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [2][0:1]; always_comb begin m[0][0] = a; m[0][1] = b; m[1][0] = s; m[1][1] = q; o = 0; foreach (m[i, j]) o = o * 3 + m[i][j]; end assign e = ((a * 32'd3 + b) * 3 + m[1][0]) * 3 + m[1][1];
endmodule
