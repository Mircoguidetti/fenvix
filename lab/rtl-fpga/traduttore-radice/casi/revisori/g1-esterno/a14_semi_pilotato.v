module q(input clk, input we, input [3:0] a, output [7:0] o, output [7:0] p);
  wire [7:0] w; assign w[3:0] = a; reg [7:0] h = 8'hA5;
  always @(posedge clk) if (we) h[3:0] <= a;
  assign o = h; assign p = w;
endmodule
