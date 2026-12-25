typedef union packed { logic [15:0] w; logic [1:0][7:0] b; struct packed {logic [3:0] a; logic [11:0] r;} s; } u_t;
module t(input clk, input [15:0] a, input [3:0] n, input i, output u_t o, output [7:0] y);
 always_ff @(posedge clk) begin o.w <= a; o.s.a <= n; if (i) o.b[i] <= a[7:0]; end assign y = o.b[0] + o.s.r[3:0]; endmodule
