typedef struct {logic [3:0] a; logic b;} st;
module m(input st i, output st o); assign o.a = i.a + 1; assign o.b = ~i.b; endmodule
module t(input clk, input [3:0] a, output logic [3:0] y); st p, q; assign p.a = a; assign p.b = a[0]; m u(p, q); always @(posedge clk) y <= q.a ^ {4{q.b}}; endmodule
