typedef struct {logic [6:0] a; logic v;} st;
module pw(output st o); endmodule
module t(input clk, input [6:0] d, output [6:0] q);
st z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
pw u(z);
endmodule
