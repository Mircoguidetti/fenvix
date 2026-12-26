
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [1:0] x = a[1:0], y = b[1:0]; always_comb case (x + y) 2'd0: o = 1; 2'd1: o = 2; default: o = 3; endcase wire [1:0] z = x + y; always_comb e = z == 0 ? 1 : z == 1 ? 2 : 3;
endmodule
