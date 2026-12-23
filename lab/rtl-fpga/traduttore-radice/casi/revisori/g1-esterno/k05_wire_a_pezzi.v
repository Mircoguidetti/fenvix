module q(input clk, input we, input [7:0] a, output reg [7:0] o);
  wire [7:0] w; assign w[3:0] = a[7:4]; assign w[7:4] = a[3:0];
  always @(posedge clk) if (we) o <= w;
endmodule
