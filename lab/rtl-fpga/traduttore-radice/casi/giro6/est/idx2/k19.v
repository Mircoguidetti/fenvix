module k19(input clk, input [0:31] v, input a, output reg [3:0] q);
  wire [3:0] i = 4'd13 | {4{a}};
  always @(posedge clk) q <= v[i +: 4];
endmodule
