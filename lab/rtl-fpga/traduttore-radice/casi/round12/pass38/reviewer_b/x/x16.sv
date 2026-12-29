package x_p; typedef struct packed { logic [7:0] a; logic [2:0] b; logic c; } st; endpackage
module x16(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
import x_p::*; st s; always_ff @(posedge clk) s <= '{a: a, default: '0}; assign q = s.a; assign r = 32'(s);
endmodule
