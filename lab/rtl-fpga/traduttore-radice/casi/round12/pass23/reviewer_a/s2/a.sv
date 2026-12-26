//# a
package q; localparam W = 6; typedef logic [2:0] ty; function automatic int f(input int x); return x + 100; endfunction endpackage
module t (input clk, input [15:0] a, output [31:0] o, output [31:0] p); localparam W = 4; function automatic int f(input int x); return x + 1; endfunction 
generate if (1) begin: g import q::*; assign o = a + W + f(a); end endgenerate
function automatic int h(input int x); import q::*; return x + W; endfunction assign p = h(a); endmodule
