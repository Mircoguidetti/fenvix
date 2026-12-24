module k18_unique_case_nomatch(input clk, input [2:0] s, input [3:0] a, output reg [3:0] q); always @(posedge clk) unique case (s) 0: q <= a; 1, 2: q <= ~a; 5: q <= 3; endcase endmodule
