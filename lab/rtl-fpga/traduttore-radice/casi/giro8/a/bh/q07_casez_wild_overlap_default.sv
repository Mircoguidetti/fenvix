module q07_casez_wild_overlap_default(input clk, input [2:0] a, output reg [3:0] q); always @(posedge clk) casez (a) 3'b???: q <= a; default: q <= 5; endcase endmodule
