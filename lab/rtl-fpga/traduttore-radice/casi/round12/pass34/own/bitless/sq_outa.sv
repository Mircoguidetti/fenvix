typedef struct {logic [6:0] a; logic v;} st;
module pw(output int o [$]); assign o = '{1,2}; endmodule
module sq_outa(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; int z [$]; pw u(z); endmodule
