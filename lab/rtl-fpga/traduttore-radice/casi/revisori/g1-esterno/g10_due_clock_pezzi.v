module q(input clk, input clkb, input we, input [7:0] a, output [7:0] o);
  reg [7:0] h = 8'hA5;
  always @(posedge clk) if (we) h[3:0] <= a[3:0];
  always @(negedge clkb) if (we) h[7:4] <= a[7:4];
  assign o = h;
endmodule
