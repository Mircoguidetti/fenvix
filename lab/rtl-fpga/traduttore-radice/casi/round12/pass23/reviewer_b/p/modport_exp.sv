interface I; logic [7:0] d; modport m(input .x(d[3:0])); endinterface module c(I.m p, output [3:0] o); assign o=p.x; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
I ii(); assign ii.d=a; wire [3:0] o; c u(ii.m,o); assign y=o; assign r=a[3:0];

endmodule
