package i_dep_widp; localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31; endpackage
package i_dep_wido; localparam logic [31:0] D = 3; localparam logic [31:0] X = 2; localparam logic U = 1'b0; localparam logic [15:0] V = 16'h31; endpackage
package i_dep_widq; import i_dep_widp::D; import i_dep_widp::X; import i_dep_widp::U; import i_dep_widp::V; localparam logic [3:0] E = i_dep_widp::D; localparam logic [3:0] Y = i_dep_widp::X; localparam logic W=U; localparam logic [7:0] Z=V; endpackage
module i_dep_wid(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D=i_dep_widq::E; localparam logic [3:0] X=i_dep_widq::Y; localparam logic U=i_dep_widq::W; localparam logic [7:0] V=i_dep_widq::Z;
  wire [D + X:0] m = '1;
  always_ff @(posedge clk) y <= a + 8'($bits(m));
endmodule
