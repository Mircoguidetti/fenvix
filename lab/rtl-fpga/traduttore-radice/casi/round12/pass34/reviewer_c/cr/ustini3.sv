module t(input clk, input [6:0] d, output [6:0] q);
typedef struct {logic [6:0] a; logic b;} st; st s = '{5, 1}; always @(posedge clk) s.a <= d; assign q = s.a;
endmodule
