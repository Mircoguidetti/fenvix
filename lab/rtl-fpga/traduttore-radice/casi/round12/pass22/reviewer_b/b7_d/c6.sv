module t(input clk, input [3:0] a, output reg [3:0] y,z); always @(posedge clk) begin y=a; y=y+1; end always @(posedge clk) z<=a; endmodule
