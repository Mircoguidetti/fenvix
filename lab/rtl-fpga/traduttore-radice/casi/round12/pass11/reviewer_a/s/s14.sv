module s14(input clk, input [3:0] a, b, input [7:0] d, output logic [7:0] q, output logic [7:0] m, output logic v);
 typedef union packed { logic [7:0] w; struct packed { logic [1:0][2:0] p; logic [1:0] t; } s; } u_t; u_t u [3]; typedef struct { logic [3:0] x; u_t y; } np_t;
 always_ff @(posedge clk) begin u[a % 3].s.p[b[0]] <= d[2:0]; if (b[1]) u[2].w <= u[0].w ^ d; u[1].s.t[a[1]] <= b[3]; end
 assign q = u[b % 3].w; assign m = {u[0].s.p, u[1].s.t}; always_comb v = u[a[0]].s.p[1][b[1:0] % 3];
endmodule
