module a17_casez_x_digit(input clk, input [3:0] a, output reg [2:0] q);
always @(posedge clk) casez (a) 4'b1x??: q <= 1; 4'b?1?0: q <= 2; 4'b00z1: q <= 3; default: q <= 5; endcase
endmodule
