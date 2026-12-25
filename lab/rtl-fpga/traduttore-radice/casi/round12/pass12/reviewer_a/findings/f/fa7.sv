module fa7(input clk, rst, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
 typedef struct packed signed { logic [3:0] x; logic [3:0] y; } p_t; typedef union packed { p_t s; logic [7:0] b; } u_t; u_t u, v;
 always_ff @(posedge clk iff !rst) u.s <= '{x: a[3:0], default: a[7:4]}; always_ff @(negedge clk) if (u.s < 0) v.b <= u.b; else v.s.x <= u.s.y;
 assign y = v.b; assign z = (u.s >>> 2);
endmodule
