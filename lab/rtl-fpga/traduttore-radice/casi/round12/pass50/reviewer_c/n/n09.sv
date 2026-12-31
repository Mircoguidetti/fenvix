module n09 (input clk, input en, input [7:0] d, e, output reg [7:0] q);
  tri [7:0] bus; bufif1 b [7:0] (bus, d, en); bufif0 c [7:0] (bus, e, en);
  always @(posedge clk) q <= bus;
endmodule
