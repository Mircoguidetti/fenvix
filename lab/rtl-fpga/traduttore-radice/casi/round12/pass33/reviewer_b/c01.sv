module skid #(parameter type T = logic [7:0])(input logic clk, rst, input logic iv, output logic ir, input T id, output logic ov, input logic or_, output T od);
  T b; logic f; assign ir = !f; assign ov = iv | f; assign od = f ? b : id;
  always_ff @(posedge clk) if (rst) f <= 0; else if (iv && ir && !or_) begin f <= 1; b <= id; end else if (or_) f <= 0;
endmodule
module t(input clk, rst, iv, or_, input [20:0] id, output ir, ov, output [20:0] od, output logic [9:0] cs);
  typedef struct packed { logic signed [4:0] a; union packed { logic [7:0] b; struct packed { logic [3:0] h, l; } n; } u; logic [7:0] c; } pk; logic v1, r1; pk d1, d2, q; assign d2 = id; assign od = q;
  skid #(.T(pk)) a(.clk, .rst, .iv, .ir, .id(d2), .ov(v1), .or_(r1), .od(d1)), b(.clk, .rst, .iv(v1), .ir(r1), .id({-d1.a, d1.u.n.l, d1.u.n.h, 8'(d1.c + d1.u.b)}), .ov, .or_, .od(q));
  always_ff @(posedge clk) cs <= rst ? '0 : ov && or_ ? cs + 10'(signed'(q.a)) : cs;
endmodule
