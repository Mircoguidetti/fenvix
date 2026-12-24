module n18_case_real_z(input clk, input [1:0] a, output reg [7:0] q); always @(posedge clk) case (a) 2'bx0: q <= 1; 2'd0: q <= 2; 2'd1: q <= 3; 2'd2: q <= 4; default: q <= 5; endcase endmodule
