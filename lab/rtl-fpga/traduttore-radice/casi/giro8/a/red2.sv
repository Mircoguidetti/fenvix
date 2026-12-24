module s_1009(input clk, input rst, input [7:0] a, input [3:0] b, input signed [0:0] c, input [12:0] d, input signed [2:0] i, output reg signed [7:0] q0, output reg signed [19:0] q1, output reg signed [8:0] q2);
  reg [7:0] t0;
  reg [15:0] t1;
  reg [8:0] t2;
  reg [7:0] u0;
  reg [11:0] u1;
  initial begin q0 = 40 ; q1 = 673994 ; q2 = 3 ; end
  always @* begin u0 = ( c ^ a [ i ] ) ; u1 = ( c - d ) ; u0 [ i ^ 1 ] = ( ( a - i ) < a ) ; u0 += ( ( u1 [ 5 : 4 ] < c ) >= ( u0 ^ d ) ) ; end
  always @(posedge clk or posedge rst) if ( rst ) begin q0 <= 40 ; q1 <= 673994 ; q2 <= 3 ; end else begin t0 = ( i != 4'd7 ) ; t1 = ( u1 ? q1 [ 6 : 4 ] : u0 [ 4 : 3 ] ) ; t2 = u0 ; if ( ( ( t0 [ i ] == q0 ) && ( a ? b : 4'd15 ) ) ) begin if ( ( ( & ( $signed ( t1 ) ) ) - q1 [ 18 : 12 ] ) ) begin t0 = ( ( ( - 3'sd0 ) | $signed ( t2 ) ) >> i ) ; t1 -= ( i << i ) ; t0 = ( q1 | t2 ) ; end end begin q0 <= ( d | a ) ; if ( t0 ) begin case ( b ) 4'b0011 : begin q1 [ 13 : 6 ] <= t0 ; end 4'b1000 : begin q1 <= ( ( ~ ( q0 ) ) ^ ( ^ ( u0 [ i ] ) ) ) ; end default : begin q1 <= q1 + ( ( ( - 3'sd3 ) < $signed ( u1 ) ) + ( c >>> i ) ) ; end endcase { q1 [ 4 : 1 ] , q0 } <= b ; end end begin if ( u1 [ i ] ) begin { q2 [ 3 : 1 ] , q0 } <= ( ( q1 ^ q0 [ 4 : 2 ] ) << i ) ; if ( u1 ) begin q1 <= ( ( q0 || 4'd2 ) | ( t0 [ i ] == u0 ) ) ; end if ( ( ( q2 && q0 ) + ( $signed ( b ) || q0 ) ) ) begin q1 [ 14 : 10 ] <= ( ( t2 [ 8 : 5 ] ? c : q1 [ 10 : 3 ] ) != ( $signed ( b ) << i ) ) ; q2 <= d [ 9 : 1 ] ; q0 <= q0 + ( ( - 3'sd1 ) & ( u1 >>> i ) ) ; end else begin q2 <= ( ( 4'd2 + d ) + ( q2 [ 7 : 4 ] ^ t2 ) ) ; q2 <= ( c >= a [ 7 : 4 ] ) ; end end else begin q0 <= t2 ; q0 [ 7 : 5 ] <= 9 ; q2 <= t0 ; end end end
endmodule
