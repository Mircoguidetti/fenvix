// pk1j import explicit in function
package p; localparam X = 3; endpackage 
module t(input [7:0] a, output [7:0] g, h); localparam X = 7; function automatic [7:0] f(input [7:0] x); import p::X; return x + X; endfunction assign g = f(a); assign h = a + 3; endmodule
