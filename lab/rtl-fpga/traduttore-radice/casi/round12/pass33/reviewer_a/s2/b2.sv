typedef struct packed {logic [2:0] op; logic signed [4:0] im;} f1; typedef struct packed {logic [1:0] op; logic [5:0] j;} f2; typedef union packed {f1 a; f2 b; logic [7:0] r;} u;
module t(input clk, input [7:0] d, output logic signed [11:0] y, output [7:0] z); u q; always_ff @(posedge clk) begin q.r <= d; if (q.b.op == 2) q.a.im <= q.a.im >>> 1; end assign y = q.a.im * 3; assign z = q; endmodule
