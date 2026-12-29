typedef struct {logic [6:0] a; logic v;} st;
module pw(input real i [0:1]); real k [0:1]; assign k = i; endmodule
module ra_ini(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; real z [0:1] = '{1.5,2.5}; pw u(z); endmodule
