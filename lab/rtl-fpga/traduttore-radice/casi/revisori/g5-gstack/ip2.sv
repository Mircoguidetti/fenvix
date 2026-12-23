module q(input clk, input [3:0] d, output [7:0] o, output [3:0] c);
  reg [7:0] a; initial a = 8'hA5; reg [3:0] k; initial k = 4'd5;
  always @(posedge clk) begin if (d[0]) a[3:0] <= d; if (d[1]) a[7:4] <= d; end
  assign o = a; assign c = k;
endmodule
