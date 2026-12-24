module c01_case_x_dup(input clk, input [1:0] a, output reg [2:0] q);
always @(posedge clk) case (a) 2'b0x: q <= 1; 2'b00: q <= 2; 2'b01: q <= 3; 2'b11: q <= 4; default: q <= 5; endcase
endmodule
