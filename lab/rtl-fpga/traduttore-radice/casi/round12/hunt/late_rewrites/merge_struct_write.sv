module merge_struct_write(input clk, input c, input [7:0] a, b, output logic [7:0] q, r);
  typedef struct {logic [7:0] x; logic [7:0] y;} p_t;
  p_t p, p2;
  always_ff @(posedge clk) begin
    if (c) p.x <= a; if (!c) p.y <= b; p2.x <= c ? p.y : p2.x; p2.y <= c ? p.x : p.y; end
  assign q = p2.x ^ p.x; assign r = p2.y + p.y;
endmodule
