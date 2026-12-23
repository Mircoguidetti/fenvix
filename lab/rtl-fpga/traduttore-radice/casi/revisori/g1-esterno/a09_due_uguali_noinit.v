module q(input clk, input [3:0] a, output [3:0] o, output [3:0] p);
  reg [3:0] h, k;
  always @(posedge clk) begin h <= a; k <= a; end
  assign o = h; assign p = k;
endmodule
