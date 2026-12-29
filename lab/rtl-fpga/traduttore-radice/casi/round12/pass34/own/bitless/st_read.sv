typedef struct {logic [6:0] a; logic v;} st;

module st_read(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; st z  = '{a:7'd3,v:1'b1}; logic [6:0] h; always @(posedge clk) h <= z.a; endmodule
