
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb case (s) -1: o = 1; 5: o = 2; default: o = 3; endcase always_comb e = (s == 8'shff) ? 1 : s == 5 ? 2 : 3;
endmodule
