module rf_union(input clk, input [15:0] a, output [7:0] q, output [3:0] r, output logic [15:0] s);
  typedef struct packed {logic [3:0] x; logic signed [3:0] y; logic [7:0] z;} p_t; typedef union packed {p_t p; logic [15:0] w; logic [1:0][7:0] b;} u_t; u_t u, v;
  assign u.w = a; assign q = u.b[1] + u.p.y; assign r = u.p.y >>> 1; always_ff @(posedge clk) begin v.p.x <= u.p.x; v.b[0] <= u.b[1]; end assign s = v.w;
endmodule
