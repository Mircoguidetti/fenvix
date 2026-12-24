module s_1009(input clk, input rst, input [7:0] a, input [3:0] b, input signed [0:0] c, input [12:0] d, input signed [2:0] i, output reg signed [7:0] q0, output reg signed [19:0] q1, output reg signed [8:0] q2);
  reg [7:0] t0;
  reg [15:0] t1;
  reg [8:0] t2;
  reg [7:0] u0;
  reg [11:0] u1;
  initial begin q0 = 40 ; q1 = 673994 ; q2 = 3 ; end
  always @* begin u0 = ( c ^ a [ i ] ) ; u1 = ( c - d ) ; end
  always @(posedge clk or posedge rst) if ( rst ) begin q0 <= 40 ; q1 <= 673994 ; q2 <= 3 ; end else begin t0 = ( i != 4'd7 ) ; t2 = u0 ; begin q0 <= ( d | a ) ; if ( t0 ) begin { q1 [ 4 : 1 ] , q0 } <= b ; end end begin begin if ( u1 ) begin q1 <= ( ( q0 || 4'd2 ) | ( t0 [ i ] == u0 ) ) ; end begin q2 <= ( c >= a [ 7 : 4 ] ) ; end end end end
endmodule
