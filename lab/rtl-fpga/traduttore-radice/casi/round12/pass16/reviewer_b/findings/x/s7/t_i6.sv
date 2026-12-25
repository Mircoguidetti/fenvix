module drv(input [3:0] a, output [3:0] o); assign o = a + 1; endmodule
module t_i6(input clk, input [2:0] i, input [3:0] d, output logic [3:0] y); typedef struct {logic [3:0] a; logic v;} s_t; typedef struct packed {logic [3:0][3:0] a; logic v;} p_t; p_t p; always_ff @(posedge clk) p.a[i] <= d; assign y = p.a[1]; endmodule //S clk=0,i=5,d=7;clk=1 //O y //W 0 0
