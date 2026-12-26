
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0] m [4]; int i; always_comb begin i = 1; m = '{default: 4'd1}; m[i++] += 4'd3; o = {m[0], m[1], m[2], m[3]} ^ i; end assign e = 32'h1411 ^ 2;
endmodule
