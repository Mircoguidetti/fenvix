interface ii; real f; endinterface
module sub(input [6:0] i, output [6:0] o); assign o = i; endmodule
module sr(input [6:0] i, output real o); assign o = i; endmodule
module t(input clk, input [6:0] d, output [6:0] q);
typedef struct {logic [6:0] a; logic b;} st; st s, z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign z = s; assign q = r;
endmodule
