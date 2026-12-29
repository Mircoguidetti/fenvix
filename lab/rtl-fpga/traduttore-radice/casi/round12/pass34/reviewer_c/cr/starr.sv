module t(input clk, input [6:0] d, output [6:0] q);
typedef struct {logic [6:0] a; logic b;} st; st s [2]; initial s[0].a = 3; assign q = d;
endmodule
