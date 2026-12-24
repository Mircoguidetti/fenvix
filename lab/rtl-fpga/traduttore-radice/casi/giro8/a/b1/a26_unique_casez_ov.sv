module a26_unique_casez_ov(input clk, input [2:0] s, input [7:0] a, input [7:0] b, output reg [7:0] q);
always_comb begin q = 0; unique casez (s) 3'b1??: q = a; 3'b?1?: q = b; 3'b??1: q = a ^ b; default: q = 3; endcase end
endmodule
