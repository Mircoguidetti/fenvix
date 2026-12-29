module s #(parameter type T = logic [3:0], parameter T V = '1, parameter int A [3] = '{1,2,3})(input clk, input T d, output T q); always_ff @(posedge clk) q <= d + V + T'(A[1]); endmodule
module t(input clk, input signed [6:0] d, output signed [6:0] q, output [3:0] r); s #(.T(logic signed [6:0]), .A('{4,-5,6})) u(.*); s v(.clk, .d(d[3:0]), .q(r)); endmodule
