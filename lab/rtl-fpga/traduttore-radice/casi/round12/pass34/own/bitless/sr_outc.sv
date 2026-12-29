typedef struct {logic [6:0] a; logic v;} st;
module pw(input clk, output shortreal o ); always @(posedge clk) o <= 1.0; endmodule
module sr_outc(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; shortreal z ; pw u(clk, z); endmodule
