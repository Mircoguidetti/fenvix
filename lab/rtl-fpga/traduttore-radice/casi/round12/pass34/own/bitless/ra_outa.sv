typedef struct {logic [6:0] a; logic v;} st;
module pw(output real o [0:1]); assign o = '{1.5,2.5}; endmodule
module ra_outa(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; real z [0:1]; pw u(z); endmodule
