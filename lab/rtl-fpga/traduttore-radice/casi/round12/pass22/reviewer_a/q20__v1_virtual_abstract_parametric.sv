// v1 virtual/abstract: parametric class typedef
package p; class K #(parameter int W = 4); typedef logic [W-1:0] w_t; localparam int D = W * 2; endclass endpackage
module t(input [7:0] a, output [7:0] g, h); p::K#(5)::w_t x; assign x = a; assign g = x + p::K#(5)::D; assign h = a[4:0] + 10; endmodule
