typedef struct {logic [6:0] a; logic v;} st;
module pw(input int i [$]); int k [$]; assign k = i; endmodule
module sq_ini(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; int z [$] = '{1,2}; pw u(z); endmodule
