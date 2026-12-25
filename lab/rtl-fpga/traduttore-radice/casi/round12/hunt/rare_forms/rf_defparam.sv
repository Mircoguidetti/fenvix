module dp #(parameter W = 2, K = W * 2)(input [7:0] a, output [7:0] q); assign q = a[W-1:0] + K; endmodule
module rf_defparam(input clk, input [7:0] a, output [7:0] q, r); dp u(a, q); defparam u.W = 5; dp #(.K(9)) v(a, r); endmodule
