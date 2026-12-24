`begin_keywords "1364-2001"
module r02_kw2001(input clk, input [3:0] a, output reg [3:0] q); reg [3:0] logic, bit, do; always @(posedge clk) begin logic <= a; bit <= logic + 1; do <= bit; q <= do; end endmodule
`end_keywords
