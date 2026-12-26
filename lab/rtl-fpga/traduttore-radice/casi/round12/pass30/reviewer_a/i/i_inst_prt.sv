module i_inst_prtl #(parameter logic [3:0] D=1, parameter logic [3:0] X=1, parameter logic U=0, parameter logic [7:0] V=0)(input clk, input [7:0] a, output logic [7:0] y);
  
  always_ff @(posedge clk) y <= a + 8'((V[9:4] == 3 ? 5 : 9));
endmodule
module i_inst_prt(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; i_inst_prtl #(.D(D),.X(X),.U(1'bx),.V(8'h31)) u(clk, a, y);
endmodule
