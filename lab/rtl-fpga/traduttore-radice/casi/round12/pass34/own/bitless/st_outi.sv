typedef struct {logic [6:0] a; logic v;} st;
module pw(output st o ); initial o = '{a:7'd3,v:1'b1}; endmodule
module st_outi(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; st z ; pw u(z); endmodule
