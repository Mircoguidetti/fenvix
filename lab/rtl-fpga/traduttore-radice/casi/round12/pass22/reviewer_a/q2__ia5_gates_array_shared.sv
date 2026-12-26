// ia5 gates array shared
module t(input [7:0] a, output [3:0] g, h); and n[0:3](g, a[3:0], a[7]); assign h = a[3:0] & {4{a[7]}}; endmodule
