module i_loc_prt(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] D = 12; localparam logic [3:0] X = 8; localparam logic U = 1'bx; localparam logic [7:0] V = 8'h31;
  
  always_ff @(posedge clk) y <= a + 8'((V[9:4] == 3 ? 5 : 9));
endmodule
