module se2(input clk, input [2:0] a, input [79:0] b, output [4:0] y, output [4:0] z);
 typedef struct packed { logic [63:0] h; logic [2:0] v; logic [3:0] l; } t;
 typedef struct packed { logic [3:0] h; logic [2:0] v; logic [3:0] l; } u;
 t s; assign s = {b[63:0], a, b[67:64]};
 u r; assign r = {b[3:0], a, b[67:64]};
 assign y = s.v[5:1];
 assign z = r.v[5:1];
endmodule
