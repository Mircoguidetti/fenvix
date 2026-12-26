// pk1p param port in header with width from package
package p; localparam W = 3; endpackage 
module t import p::*; #(parameter N = W)(input [7:0] a, output [7:0] g, h); localparam W = 5; wire [W-1:0] x = a; assign g = x + N; assign h = a[4:0] + 3; endmodule
