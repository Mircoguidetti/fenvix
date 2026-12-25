module se3(input clk, input [11:0] a, input [79:0] b, output [15:0] y, output [15:0] z, output logic [15:0] w, output [7:0] y2, z2);
 typedef struct packed { logic [63:0] h; logic [2:0][3:0] v; logic [3:0] l; } t;
 typedef struct packed { logic [3:0] h; logic [2:0][3:0] v; logic [3:0] l; } u;
 t s; assign s = {b[63:0], a, b[67:64]};
 u r; assign r = {b[3:0], a, b[67:64]};
 assign y = s.v[4:1];
 assign z = r.v[4:1];
 assign y2 = s.v[3:2];
 assign z2 = r.v[3:2];
 always_ff @(posedge clk) w <= s.v[4:1];
endmodule
