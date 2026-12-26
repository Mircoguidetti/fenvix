// pk1h import in generate block
package p; localparam X = 3; endpackage 
module t(input [7:0] a, output [7:0] g, h); localparam X = 7; if (1) begin : b import p::*; assign g = X + a; end assign h = a + 3; endmodule
