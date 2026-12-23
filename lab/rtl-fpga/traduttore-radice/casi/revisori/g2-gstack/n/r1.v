module q(input clk, input rst_n, input [3:0] x, output o0, output [3:0] o1);
  reg r1 = 0; reg [1:0] l; reg [3:0] z = 4'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) r1 <= 1; else begin l <= x[1:0]; r1 <= r1 + 1; end
  always @(posedge clk) z <= x;
  assign o0 = r1; assign o1 = z;
endmodule
