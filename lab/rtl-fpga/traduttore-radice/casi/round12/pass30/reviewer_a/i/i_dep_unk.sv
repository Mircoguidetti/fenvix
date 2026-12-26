package i_dep_unkp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_dep_unko; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
package i_dep_unkq; import i_dep_unkp::D; import i_dep_unkp::X; import i_dep_unkp::U; import i_dep_unkp::V; localparam logic [3:0] E = i_dep_unkp::D; localparam logic [3:0] Y = i_dep_unkp::X; localparam logic W=U; localparam logic [7:0] Z=V; endpackage
module i_dep_unk(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D=i_dep_unkq::E; localparam logic [3:0] X=i_dep_unkq::Y; localparam logic U=i_dep_unkq::W; localparam logic [7:0] V=i_dep_unkq::Z;
  
  always_ff @(posedge clk) y <= a + 8'((U ? 5 : 9));
endmodule
