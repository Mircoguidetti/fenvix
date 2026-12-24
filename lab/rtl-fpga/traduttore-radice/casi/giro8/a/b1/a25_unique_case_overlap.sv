module a25_unique_case_overlap(input clk, input [2:0] s, input [7:0] a, input [7:0] b, output reg [7:0] q);
always @(posedge clk) unique case (1'b1) s[0]: q <= a; s[1]: q <= b; s[2]: q <= a ^ b; endcase
endmodule
