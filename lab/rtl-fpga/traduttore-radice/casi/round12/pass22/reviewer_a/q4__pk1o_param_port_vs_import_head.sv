// pk1o param port vs import header
package p; localparam X = 3; endpackage 
module t import p::*; #(parameter X = X + 1)(input [7:0] a, output [7:0] g, h); assign g = X + a; assign h = a + 4; endmodule
