typedef struct {logic [6:0] a; logic v;} st;
module pw(input clk, output st o ); always @(posedge clk) o <= '{a:7'd3,v:1'b1}; endmodule
module st_outc(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; st z ; pw u(clk, z); endmodule
