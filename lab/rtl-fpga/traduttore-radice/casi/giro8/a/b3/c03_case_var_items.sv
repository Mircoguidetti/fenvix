module c03_case_var_items(input clk, input [2:0] a, input [2:0] b, input [2:0] c, output reg [2:0] q);
always @(posedge clk) case (a) b: q <= 1; c, 3'd5: q <= 2; b + 3'd1: q <= 3; default: q <= 4; endcase
endmodule
