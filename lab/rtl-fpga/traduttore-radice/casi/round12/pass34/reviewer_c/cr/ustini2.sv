module t(input clk, input [6:0] d, output [6:0] q);
typedef struct {logic [6:0] a; logic [4:0] c [1:0];} st; st s; initial s.c[1] = 3; assign q = d;
endmodule
