typedef struct {logic [6:0] a; logic v;} st;
module pw(output real o ); initial o = 1.5; endmodule
module re_outi(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; real z ; pw u(z); endmodule
