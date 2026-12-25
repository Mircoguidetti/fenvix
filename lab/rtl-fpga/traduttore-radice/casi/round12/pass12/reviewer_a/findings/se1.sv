module se1(input clk, input [2:0][3:0] a, input [79:0] b, output [11:0] y, output logic [11:0] z);
 typedef struct packed { logic [63:0] h; logic [2:0][3:0] v; logic [3:0] l; } t;
 t s; assign s = {b[63:0], a, b[67:64]};
 assign y = s.v[2:1];
 always_ff @(posedge clk) z <= s.v[2:0];
endmodule
