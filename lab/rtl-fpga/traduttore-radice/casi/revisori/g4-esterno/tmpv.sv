module q(input clk, input rst_n, input [3:0] d, output [3:0] o, output [3:0] o2);
  reg [3:0] a, t = 4'd7, b = 3;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin a <= 4'd2; end else begin a <= a + d; end
  always @(posedge clk) begin b = b + t; t = d ^ b; end
  assign o = a; assign o2 = b;
endmodule
