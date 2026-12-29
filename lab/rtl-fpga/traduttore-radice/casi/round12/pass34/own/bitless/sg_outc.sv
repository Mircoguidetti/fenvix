typedef struct {logic [6:0] a; logic v;} st;
module pw(input clk, output string o ); always @(posedge clk) o <= "ab"; endmodule
module sg_outc(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; string z ; pw u(clk, z); endmodule
