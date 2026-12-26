`begin_keywords "1364-2001"
module bk(input clk, input [3:0] d, output [3:0] q); reg [3:0] logic, bit; wire [3:0] do = d; always @(posedge clk) begin logic <= do; bit <= logic; end assign q = bit; endmodule
`end_keywords
