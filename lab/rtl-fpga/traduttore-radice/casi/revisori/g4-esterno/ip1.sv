module q(input clk, input [3:0] d, output [7:0] o);
  reg [7:0] a; initial a = 8'hA5;
  always @(posedge clk) if (d[0]) a[3:0] <= d;
  assign o = a;
endmodule
