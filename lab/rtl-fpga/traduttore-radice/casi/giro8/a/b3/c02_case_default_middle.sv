module c02_case_default_middle(input clk, input [1:0] a, output reg [2:0] q);
always @(posedge clk) case (a) 2'd1: q <= 1; default: q <= 2; 2'd2: q <= 3; endcase
endmodule
