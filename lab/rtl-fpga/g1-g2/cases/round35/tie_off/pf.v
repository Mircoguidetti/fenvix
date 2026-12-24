module pf(input clk, input rst, input [7:0] d, output ready, output [7:0] ver, output [7:0] st, output reg [7:0] q);
  reg r /*verilator public_flat_rw*/ = 1'b1;
  reg [7:0] s /*verilator public_flat_rd*/;
  assign ready = r; assign ver = 8'h42; assign st = s;
  initial q = 8'd3; initial s = 8'd4;
  always @(posedge clk) begin r <= !d[0] | rst; s <= s + 8'd1; if (rst) q <= 0; else q <= q + d; end
endmodule
