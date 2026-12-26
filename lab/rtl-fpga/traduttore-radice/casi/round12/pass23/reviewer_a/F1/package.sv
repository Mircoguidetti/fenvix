//# package
package p; function automatic [31:0] avg(input signed [7:0] a, input [31:0] acc); avg = acc + 32'(a / 3); endfunction endpackage
module c #(parameter [31:0] K = 0)(input [7:0] d, output [31:0] o); assign o = d + K; endmodule
module t(input clk, input [7:0] d, input [31:0] acc, output [31:0] o, q); c #(.K(p::avg(8'sd9, 32'd1))) u(d, q); assign o = p::avg(d, acc); endmodule
