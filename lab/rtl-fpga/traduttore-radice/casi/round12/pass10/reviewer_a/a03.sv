module a03(input clk, input [4:0] r, input [7:0] d, input we, output [7:0] q, output reg [255:0] t, output [7:0] z);
  always @(posedge clk) if (we) t[(31 - r)*8 +: 8] <= d;
  wire [7:0] at = 8'd248 - {r, 3'b0};
  assign q = t[at +: 8];
  assign z = t[{r,3'b111} -: 8];
endmodule
