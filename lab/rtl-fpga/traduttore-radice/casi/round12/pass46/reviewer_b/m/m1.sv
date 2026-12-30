module m1 (input ca, cb, rn, input [3:0] d, input en, output [15:0] y, output [3:0] z);
 logic [0:3][3:0] p; logic [15:0] u; typedef struct packed {logic v; logic [3:0] a; logic [2:0] cnt;} s_t; s_t s0, s1;
 assign p[0] = d ^ {4{en}}; always_ff @(posedge ca) p[1:3] <= p[0:2];
 assign u[3:0] = p[3]; always_ff @(posedge cb or negedge rn) if (!rn) u[11:4] <= 0; else u[11:4] <= {u[7:0]}; assign u[15:12] = u[11:8] + u[3:0];
 always_comb begin s0.v = en; s0.a = u[7:4]; end always_ff @(posedge ca) s0.cnt <= s0.cnt + s0.v;
 always_ff @(posedge cb) if (s0.v) s1 <= s0; assign y = {u[15:4], p[2]}; assign z = s1.a ^ s1.cnt;
endmodule
