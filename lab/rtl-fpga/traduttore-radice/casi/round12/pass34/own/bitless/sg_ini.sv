typedef struct {logic [6:0] a; logic v;} st;
module pw(input string i ); string k ; assign k = i; endmodule
module sg_ini(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; string z  = "ab"; pw u(z); endmodule
