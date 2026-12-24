module sp1(input clk, input rst_n, input [5:0] d, input [5:0] e, output [5:0] o, output [5:0] p, output reg [5:0] z);
  reg a = 0, b = 0; reg [5:0] q, r;
  always @(posedge clk) begin a = d[0] ^ b; q <= d + r; end
  always @(posedge clk) begin b = e[0]; r <= e + q + {5'd0, a}; end
  always @(posedge a) z <= q;
  always @(posedge b) z[0] <= q;
  assign o = q; assign p = r;
endmodule
