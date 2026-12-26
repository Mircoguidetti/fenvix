//# p3
module t(input clk, input [2:0] a, output [7:0] o, output x, y, z); buf (o[0], o[1], a[0]); not (o[2], o[3], a[1]); xnor (o[4], a[0], a[1], a[2]); nand (o[5], a[0], a[1], a[2]); nor (o[6], a[0], a[1], a[2]); xor (o[7], a[0], a[1], a[2]); 
primitive_mux m(x, a[0], a[1], a[2]); assign y = a <-> 3'd3, z = a[0] -> a[1]; endmodule
primitive primitive_mux(o, s, a, b); output o; input s, a, b; table 0 1 ? : 1; 0 0 ? : 0; 1 ? 1 : 1; 1 ? 0 : 0; ? 1 1 : 1; ? 0 0 : 0; endtable endprimitive
