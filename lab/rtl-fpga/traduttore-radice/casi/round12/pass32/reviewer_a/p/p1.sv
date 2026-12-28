// p1 export star, own package name wins
package a; localparam K = 3; localparam J = 1; endpackage package b; localparam K = 5; import a::*; export *::*; localparam L = J; endpackage
module t(input clk, output [3:0] y); import b::*; assign y = K; endmodule
