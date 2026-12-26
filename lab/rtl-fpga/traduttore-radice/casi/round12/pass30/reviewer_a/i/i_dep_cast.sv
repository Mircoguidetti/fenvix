package i_dep_castp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_dep_casto; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
package i_dep_castq; import i_dep_castp::D; import i_dep_castp::X; import i_dep_castp::U; import i_dep_castp::V; localparam logic [3:0] E = i_dep_castp::D; localparam logic [3:0] Y = i_dep_castp::X; localparam logic W=U; localparam logic [7:0] Z=V; endpackage
module i_dep_cast(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D=i_dep_castq::E; localparam logic [3:0] X=i_dep_castq::Y; localparam logic U=i_dep_castq::W; localparam logic [7:0] V=i_dep_castq::Z;
  logic [7:0] m [4'(D + X)];
  always_ff @(posedge clk) y <= a + 8'($size(m));
endmodule
