module q(input clk, input rst, input [3:0] a, output [3:0] o);
  reg [3:0] r; always @(posedge clk) if (rst) r <= #1 0; else r <= #1 r + a; assign o = r;
endmodule
