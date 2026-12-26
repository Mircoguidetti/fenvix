package i_dep_fewp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_dep_fewo; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
package i_dep_fewq; import i_dep_fewp::D; import i_dep_fewp::X; import i_dep_fewp::U; import i_dep_fewp::V; localparam logic [3:0] E = i_dep_fewp::D; localparam logic [3:0] Y = i_dep_fewp::X; localparam logic W=U; localparam logic [7:0] Z=V; endpackage
module i_dep_few(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D=i_dep_fewq::E; localparam logic [3:0] X=i_dep_fewq::Y; localparam logic U=i_dep_fewq::W; localparam logic [7:0] V=i_dep_fewq::Z;
  logic [7:0] m [D + X];
  always_ff @(posedge clk) y <= a + 8'($size(m));
endmodule
