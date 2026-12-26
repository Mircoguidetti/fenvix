package pa; localparam logic [3:0] D = 12, X = 8; endpackage
package pb; import pa::*; export *::*; localparam logic [3:0] Z = D; endpackage
module t(input clk, output [15:0] y); import pb::D; import pa::X; logic [7:0] mm [D + X]; assign y = $size(mm); endmodule
