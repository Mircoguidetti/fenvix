module tp #(parameter type T = logic [3:0])(input T a, output T q); assign q = a >>> 1; endmodule
module rf_type_param(input clk, input [7:0] a, output [7:0] q, r, output [3:0] s); tp #(logic signed [7:0]) u(a, q); tp #(logic [7:0]) v(a, r); tp w(a[3:0], s); endmodule
