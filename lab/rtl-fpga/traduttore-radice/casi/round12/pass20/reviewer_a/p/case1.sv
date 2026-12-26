
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb case (s) 8'hff: o = 1; 9'h1ff: o = 2; default: o = 3; endcase always_comb e = (s === 8'hff) ? 1 : 3;
endmodule
