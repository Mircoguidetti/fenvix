// s17 user primitive comb and seq
primitive mx(o, s, x, y); output o; input s, x, y; table 0 0 ? : 0; 0 1 ? : 1; 1 ? 0 : 0; 1 ? 1 : 1; ? 0 0 : 0; ? 1 1 : 1; endtable endprimitive
module t(input [7:0] a, output [7:0] g, h); mx m(g[0], a[0], a[1], a[2]); assign g[7:1] = 0; assign h = a[0] ? a[2] : a[1]; endmodule
