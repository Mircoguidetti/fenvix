// l1 export star star, chain of three packages
package p1; localparam logic [3:0] K = 4'b0x01; endpackage package p2; import p1::*; export *::*; localparam int U = K[0]; endpackage package p3; import p2::*; export *::*; endpackage
module t(input clk, output [3:0] y); import p3::*; if (K[2]) assign y = 1; else assign y = 2; endmodule
