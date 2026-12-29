typedef struct {logic [6:0] a; logic v;} st;
module t(input clk, input [6:0] d, output [6:0] q);
st z [0:1]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
st y  [0:1]; assign z = y;
endmodule
