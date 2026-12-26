// ie interface
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage
interface i_t; import p::*; import q::X; logic [X-1:0] x; endinterface
module t(input [7:0] a, output [7:0] g, h); i_t i(); assign i.x = a; assign g = i.x; assign h = a[4:0]; endmodule
