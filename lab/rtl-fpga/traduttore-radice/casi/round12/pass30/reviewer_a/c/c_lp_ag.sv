module c_lp_ag(input clk, input [7:0] a, output logic [7:0] y);
  typedef struct packed {logic a; logic [1:0] b;} S; localparam S Y = 3'bx10; 
  localparam logic [7:0] Q = (Y.b == 2) ? 8'd5 : 8'd9;
  always @(posedge clk) y <= a + Q;
endmodule
