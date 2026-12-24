module gf1021_c2 #(parameter N = 6, parameter signed [5:0] K = 6) (input clk, input signed [7:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf1021(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg signed [7:0] q1, output [15:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [7:0] x, input [7:0] y); reg signed [8:0] t; t = ^ 'h778371d6; begin if (~^ (x |  s3)  ^~  {PS, PU, e} *  g) begin t =  ! f; end end if (x) return x | 
      d; return t; endfunction
  function automatic [9:0] f1(input signed [7:0] x, input signed [7:0] y); reg [4:0] t; t = c ^~  g; begin t =  | ((h |  '1) *  (k |  t[3:2])); begin if ('h30addef4 <<<  2) begin t =  (t[1] ==  ~| c) %  7; t[2:2] *= d >>>  2 >  e ? (s3 >  c) <<<  c:  a; end else begin begin t =  (f
      !=  f) +  s3[2:2]; t =   (y &  k[a +: 2]) // y + z
  <<<  (int'(c) ? g[c +: 3] &  b :  8 ? PS :  h[s3 +: 1]); t[3:3] ^= (1'd0 ~^  y) *  ~^
      k[37:25] ? e >=  1 :  1'd0 ^~  c; end end end end if (~| {1{8'(c)}}) return e[4:3] <=  e ==  $unsigned(k); return t; endfunction
  byte unsigned r0;
  always @(posedge clk) begin r0[6] <=  a; q0 <= r0 ; end
  logic [69:0] r1 = 0;
  always @(posedge clk) begin r1 <=  ! {g}; q1 <= r1 ; end
  wire [7:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1021_c2 #(29) u2 (.clk(clk), .x(32'shd19c557 <<  2), .y(9'(c) &&  1'd1 ? d ==  f :  - e), .v(v2), .z(z2));
  logic [30:0] r3;
  always @(posedge clk) begin r3 <=  {a} ===  {g}; q3 <= r3 + 1; end
endmodule
