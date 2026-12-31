module cg (input logic ck, e, output logic q); logic l; always @(ck or e) if (!ck) l <= e; assign q = ck & l; endmodule
module t (input logic clk, en, input logic [3:0] d, output logic [3:0] r, q); logic g; cg c (.ck(clk), .e(en), .q(g));
  always_ff @(posedge clk) r <= d; always_ff @(posedge g) q <= r; endmodule
