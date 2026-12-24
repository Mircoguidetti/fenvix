module n16_case_wide_lbl(input clk, input [1:0] a, output reg [7:0] q); always @(posedge clk) case (a) 3'd5: q <= 1; 3'd1: q <= 2; 3'd2: q <= 3; 3'd3: q <= 4; default: q <= 5; endcase endmodule
