typedef struct {logic [6:0] a; logic v;} st;
module pw(input real i  = 1.5); endmodule
module re_deflt(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; pw u(); endmodule
