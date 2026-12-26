module chk(input clk, input [7:0] a, output logic [7:0] z); always_ff @(posedge clk) z<=a+z; endmodule module m(input clk, input [7:0] a, output [7:0] o); assign o=~a; endmodule bind m chk c(.clk,.a(o),.z());
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] o; m u(clk,a,o); assign y=o; assign r=8'(~a);

endmodule
