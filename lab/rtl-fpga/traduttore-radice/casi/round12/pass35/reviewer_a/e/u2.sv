typedef struct {logic [7:0] x; logic v;} s_t;
module m(input s_t i, output s_t o); assign o=i; endmodule
module t(input clk, input [7:0] a, output [7:0] y); s_t s[2], r[2]; assign s[0].x=a; assign s[1].x=~a; assign s[0].v=1; assign s[1].v=0; m u[1:0](.i(s),.o(r)); assign y=r[0].x^r[1].x; endmodule
