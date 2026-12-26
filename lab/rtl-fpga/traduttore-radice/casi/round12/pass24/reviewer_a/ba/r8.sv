package cfg; localparam int DEPTH = 6; typedef struct packed {int n; int m;} c_t; localparam c_t C = '{n: 6, m: 4}; endpackage
module r8 import cfg::*; (input clk, output [7:0] o, p, output e1, e2); function automatic logic [7:0] f(input int m); logic [3:0] v; v = 0; for (int i = 0; i < m; i++) v[i] = i[0] ^ 1; f = v; endfunction
localparam logic [7:0] K = f(DEPTH), L = f(C.n); assign o = K; assign e1 = K != 5; assign p = L; assign e2 = L != 5;
endmodule
