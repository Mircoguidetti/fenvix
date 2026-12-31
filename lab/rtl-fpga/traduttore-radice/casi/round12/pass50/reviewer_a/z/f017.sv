module t(input clk, input [7:0] a, output logic [7:0] y);
 always_comb case (a) inside [0:3]: y=1; 8'b1???_????: y=2; default: y=3; endcase
endmodule
