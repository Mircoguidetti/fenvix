module case_repeated_no_default(input clk, input [1:0] s, input a, output reg [5:0] q); always @(posedge clk) case (s) 2'd1: q <= 1; 2'd2: q <= 2; 2'd3: q <= 3; 2'd1: q <= 4; endcase endmodule
