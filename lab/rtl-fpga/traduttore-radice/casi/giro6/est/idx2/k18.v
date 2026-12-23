module k18(input clk, input [0:31] v, input [3:0] j, output reg [3:0] q);
  wire [3:0] i = (j > 4'd12) ? 4'd12 : j;
  always @(posedge clk) q <= v[i +: 4];
endmodule
