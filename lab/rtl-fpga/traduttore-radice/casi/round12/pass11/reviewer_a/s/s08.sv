package s08k; typedef enum logic [3:0] { A[3], B = 7, C } e_t; let mx(x, y) = x > y ? x : y; typedef struct packed { logic signed [4:0] s; logic [2:0] u; } p_t; endpackage
module s08 import s08k::*; (input clk, input [7:0] a, b, output logic [7:0] x, output e_t e, output logic y, z, output logic signed [9:0] w);
 p_t p; assign p = a; always_comb x = mx(a, b); always_ff @(posedge clk) e <= a[1:0] == 0 ? A1 : a[0] ? B : C;
 always_comb y = a inside {[5:9], [200:$], 8'b0001_???1}; always_comb z = (e === B) | (a !== b) & $isunknown(b);
 always_comb w = p.s >>> p.u[1:0] | signed'(b[3:0]) * p.s; endmodule
