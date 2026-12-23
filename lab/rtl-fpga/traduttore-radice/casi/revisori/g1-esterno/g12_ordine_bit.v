module q(input clk, input we, input [7:0] a, output [7:0] o);
  reg [0:7] h = 8'hA5; reg [11:4] k = 8'h3C;
  always @(posedge clk) if (we) h[0:3] <= a[3:0];
  always @(posedge clk) if (we) h[4:7] <= a[7:4];
  always @(posedge clk) if (we) k[7:4] <= a[3:0];
  always @(posedge clk) if (we) k[11:8] <= a[7:4];
  assign o = h ^ k;
endmodule
