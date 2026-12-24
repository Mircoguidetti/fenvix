//C clk=2
module q_arrcmp(input clk, input [3:0] a [0:3], input [3:0] b [0:3], output reg e, output reg [3:0] s [0:1]); always @(posedge clk) begin e <= a == b; s <= a[1:2]; end endmodule
