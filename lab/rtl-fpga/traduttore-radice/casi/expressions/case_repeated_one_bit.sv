module case_repeated_one_bit(input clk, input s, input a, output reg [5:0] q); always @(posedge clk) case (s) 1'b1: q <= 1; 1'b1: q <= 2; default: q <= 6'h21; endcase endmodule
