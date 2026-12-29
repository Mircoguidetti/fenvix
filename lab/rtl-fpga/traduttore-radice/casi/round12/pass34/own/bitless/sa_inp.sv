typedef struct {logic [6:0] a; logic v;} st;
module pw(input st i [0:1]); endmodule
module sa_inp(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; st z [0:1]; pw u(z); endmodule
