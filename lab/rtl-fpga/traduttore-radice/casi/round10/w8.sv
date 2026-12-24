module w8(input clk, input sel, input x, input [5:0] e, output reg [5:0] q10);
  reg a5 = 0; reg b = 0; always @(posedge clk) begin a5 = ~a5; b = x; end
  wire [2:0] k; assign k[0] = b; assign k[1] = k[0] & ~sel; assign k[2] = k[1] ^ e[0];
  always_ff @(posedge a5 iff k[2]) q10 <= e;
endmodule
