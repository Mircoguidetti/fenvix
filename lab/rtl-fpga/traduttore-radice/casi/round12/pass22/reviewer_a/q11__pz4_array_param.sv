// pz4 array param
module sub #(parameter int A [3] = '{1,2,3})(input [7:0] a, output [15:0] o); assign o = A[a[1:0] % 3]; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #('{4,5,6}) u(a, g); assign h = 4 + (a[1:0] % 3); endmodule
