module q(input clk, input we, input [7:0] a, output [7:0] o);
  reg [7:0] h = 8'hA5;
  always @(posedge clk) if (we) h[3:0] <= a[3:0];
  always @(posedge clk) if (a[7]) h[6] <= a[6];
  assign o = h;
endmodule
