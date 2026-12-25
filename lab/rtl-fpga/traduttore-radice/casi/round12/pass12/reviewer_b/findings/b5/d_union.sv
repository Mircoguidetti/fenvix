//T d_union
module d_union(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
typedef union packed {logic [15:0] w; logic [1:0][7:0] b; struct packed {logic [3:0] h; logic [11:0] l;} s;} u_t; u_t u; always_ff @(posedge clk) begin u.b[i[0]]<=a; if (s) u.s.h<=b[3:0]; end assign z=u.w, y=u.s.l[7:0];
endmodule
