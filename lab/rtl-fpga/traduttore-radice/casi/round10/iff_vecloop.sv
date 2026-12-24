module iff_vecloop(input clk, input sel, input [5:0] e, output reg [5:0] q10);
  reg a5 = 0; always @(posedge clk) a5 <= ~a5;
  wire [2:0] k; assign k[2] = k[1] ^ e[0]; assign k[0] = a5; assign k[1] = k[0] & ~sel; 
  always_ff @(posedge a5 iff k[2]) q10 <= e;
endmodule
