package i_dep_prtp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_dep_prto; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
package i_dep_prtq; import i_dep_prtp::D; import i_dep_prtp::X; import i_dep_prtp::U; import i_dep_prtp::V; localparam logic [3:0] E = i_dep_prtp::D; localparam logic [3:0] Y = i_dep_prtp::X; localparam logic W=U; localparam logic [7:0] Z=V; endpackage
module i_dep_prt(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D=i_dep_prtq::E; localparam logic [3:0] X=i_dep_prtq::Y; localparam logic U=i_dep_prtq::W; localparam logic [7:0] V=i_dep_prtq::Z;
  
  always_ff @(posedge clk) y <= a + 8'((V[9:4] == 3 ? 5 : 9));
endmodule
