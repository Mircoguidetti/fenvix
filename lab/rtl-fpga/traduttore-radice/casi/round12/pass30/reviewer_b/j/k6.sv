// t - clk=2
module t(input clk, input signed [31:0] d, input [7:0] a, output reg [7:0] q); always @(posedge clk) if(d>=32'sh12345678) q<=a; else q<=q+1; endmodule
