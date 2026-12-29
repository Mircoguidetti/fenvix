interface i; typedef struct {logic [3:0] a; logic b;} s; s v; endinterface
module t(input clk, input [3:0] a, output [3:0] y); i x(); assign x.v.a=a; assign x.v.b=1; assign y=x.v.a; endmodule
