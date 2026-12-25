module gg1(input clk, input [7:0] a, b, output logic [7:0] y, output logic [15:0] z);
 typedef union packed { logic [15:0] w; struct packed { logic [7:0] h, l; } s; logic [3:0][3:0] n; } u_t; u_t u;
 always_ff @(posedge clk) begin u.s.h <= a; u.n[0] <= b[3:0]; u.w[7:4] <= a[3:0] ^ b[7:4]; end assign y = u.n[2] + u.s.l; assign z = {<<4{u}};
endmodule
