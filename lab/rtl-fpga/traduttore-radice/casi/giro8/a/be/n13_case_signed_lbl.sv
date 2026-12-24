module n13_case_signed_lbl(input clk, input signed [1:0] a, output reg [7:0] q); always @(posedge clk) case (a) -1: q <= 1; 1: q <= 2; -2: q <= 3; -1: q <= 4; default: q <= 5; endcase endmodule
