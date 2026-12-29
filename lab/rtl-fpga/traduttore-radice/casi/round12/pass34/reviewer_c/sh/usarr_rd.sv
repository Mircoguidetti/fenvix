typedef struct {logic [6:0] a; logic v;} st;
module t(input clk, input [6:0] d, output [6:0] q);
st z [0:1]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
assign z[0] = '{d,1'b1}; wire b = z[0] == z[0]; logic [6:0] r2; always @(posedge clk) r2 <= {7{b}};
endmodule
