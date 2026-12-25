module se6(input clk, input [2:0][6:0] a, input [23:0][3:0] b, output [83:0] y, output [6:0] c, output logic [31:0] w, output logic [71:0] z, output logic [71:0] zz, output [31:0] p);
 typedef struct packed { logic [2:0][6:0] v; logic [3:0] l; } t;
 typedef struct packed { logic [3:0] h; logic [23:0][3:0] v; logic [3:0] l; } u;
 t s; assign s = {a, b[0]};
 u r; assign r = {b[3], b, b[1]};
 assign y = s.v[13:2];
 assign c = s.v[2];
 assign w = r.v[27:20];
 assign z = r.v[25:8];
 always_ff @(posedge clk) zz <= r.v[30:13];
 assign p = r.v[40:33] ^ 32'(a);
endmodule
