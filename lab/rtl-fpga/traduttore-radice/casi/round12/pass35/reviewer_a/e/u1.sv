module t(input clk, input [7:0] a, output [7:0] y); typedef struct {logic [7:0] x; logic v;} s_t; s_t s; assign s.x=a; assign s.v=a[0]; assign y=s.v?s.x:0; endmodule
