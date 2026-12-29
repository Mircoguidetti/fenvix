typedef struct {logic [6:0] a; logic v;} st;
module pw(input clk, output real o [0:1]); always @(posedge clk) o <= '{1.5,2.5}; endmodule
module ra_outc(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; real z [0:1]; pw u(clk, z); endmodule
