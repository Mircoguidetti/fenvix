module b08_rhs_x_part(input clk, input [1:0] a, output reg [7:0] q);
always @(posedge clk) case (a) 0: q <= 8'b1x0x_1010; 1: q <= {4'bx, a, 2'b11}; 2: q <= 'x; default: q <= 8'hzx; endcase
endmodule
