module e1(input clk, input [7:0] a, input [7:0] n, output logic [7:0] q, r, s, t); typedef struct packed {logic [3:0] h, l;} st; st v; assign v = a;
 always @(v.h) q = n; always @({a[7:4]}) r = n; always @(posedge a) s <= n; always @(a[7:4]) t = n; endmodule
