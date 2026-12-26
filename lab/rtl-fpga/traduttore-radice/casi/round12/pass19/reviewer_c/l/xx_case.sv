module t(input clk, input [2:0] a, input [7:0] d, output reg [7:0] q);
always_comb case (a % a + 3'd1) 3'd1: q = d; default: q = 7; endcase
endmodule
