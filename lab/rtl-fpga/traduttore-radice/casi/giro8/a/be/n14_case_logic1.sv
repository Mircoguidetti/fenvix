module n14_case_logic1(input clk, input a, output reg [7:0] q); always @(posedge clk) case (a) 1'b1: q <= 1; 1'b1: q <= 2; default: q <= 5; endcase endmodule
