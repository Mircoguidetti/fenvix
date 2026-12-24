module a16_casex_x_sel(input clk, input [3:0] a, output reg [2:0] q);
always @(posedge clk) casex (a) 4'b1xxx: q <= 1; 4'bx1x0: q <= 2; 4'b00z1: q <= 3; default: q <= 0; endcase
endmodule
