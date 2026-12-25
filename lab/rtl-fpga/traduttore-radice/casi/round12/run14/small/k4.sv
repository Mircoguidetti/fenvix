module k4(input clk, input [48:0] i, input [7:0] c, input [99:0] big, output logic a, output [3:0] b, output [40:0] d, output [89:0] e, output [66:0] f, output [79:0] h, output [83:0] j);
 typedef struct packed { logic [27:0] h; logic [2:0][6:0] v; } s_t; s_t q; always_ff @(posedge clk) q <= i;
 typedef struct packed { logic [2:0][32:0] v; } t_t; t_t t; always_ff @(posedge clk) t <= big;
 assign a = c[4:3] >= q.v[16:5]; assign b = q.v[5:3]; assign d = q.v[9:3]; assign e = t.v[4:2]; assign f = t.v[4:3]; assign h = {t.v[3:2], c}; assign j = q.v[16:5];
endmodule
