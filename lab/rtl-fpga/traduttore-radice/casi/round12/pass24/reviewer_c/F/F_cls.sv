package pa; class sat #(int W = 4); static function automatic logic [7:0] f(input logic [7:0] x); return x + 8'(W); endfunction endclass endpackage
package pb; class sat #(int W = 4); static function automatic logic [7:0] f(input logic [7:0] x); return x ^ 8'(W); endfunction endclass endpackage
module top(input [7:0] a, output [7:0] y, e, z, g);
  assign y = pa::sat#(5)::f(a); assign e = a + 8'd5;
  assign z = pb::sat#(5)::f(a); assign g = a ^ 8'd5;
endmodule
