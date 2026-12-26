module i_inst_fewl #(parameter logic [3:0] D=1, parameter logic [3:0] X=1, parameter logic U=0, parameter logic [7:0] V=0)(input clk, input [7:0] a, output logic [7:0] y);
  logic [7:0] m [D + X];
  always_ff @(posedge clk) y <= a + 8'($size(m));
endmodule
module i_inst_few(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; i_inst_fewl #(.D(D),.X(X),.U(1'bx),.V(8'h31)) u(clk, a, y);
endmodule
