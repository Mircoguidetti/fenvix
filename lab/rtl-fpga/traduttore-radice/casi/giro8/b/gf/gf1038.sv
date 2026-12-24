module gf1038(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg [0:0] q1, output [12:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= $unsigned($unsigned(s3)) ~^  b <<  'h5;
  logic signed [3:0] w1; always @(*) begin w1 = e  <=  s3[2:2]  ===  k ? ~& f[11:5]? h[3] -  g :  ~| c /* x */ :  (a
~^  s3) >=  int'(a); begin if (a	%  3) begin begin if (f ==  k[24:17]) begin w1 =  b /* x */ /  8; end end w1 =  ! (~^ b); end else begin w1 <<<= b; end end w1 =  ! '1; end
  always @(posedge clk) q1 <= w1;
  wire signed [2:0] w2 = $unsigned({PU, k[32]});
  assign q2 = f;
  integer r3 = 1;
  always @(posedge clk) begin casez (c) 4'b?01?: begin r3 <=  (h[29] ? g :  e) ^~  f; begin begin if ($signed(k[d[2:0] +: 3]) ? c :  g) begin r3[29:17] <=  g <<  0; end else begin r3 <=  a +  f ~^  // y + z
  g[13:9] /  3; r3 <=
       (f[7] ==  PS) <<<  5 &&  k /  5'd9 !=   ~| b; end end end end 4'b1???: begin case (c[1:0]) 3'd2, 0: begin r3[24:17] <=  w1[2:1] *  (g[10:1] &  g[14:6]); end 1: begin casez (c) -2: begin r3 <=  ((9'd29^~  g) !=  c) <<  ! 9'b111010001; r3[20] <=  PN; end 5: begin r3[22:20] <=  (c ~^  (b |  h)) <<<  8; r3[31:24] <=  e <<  9; end 4'b?000: begin r3[d[1:0] +: 3] <=  (g[14:12] >>  8 >=  h) %  16; r3[13] <= /* x */  d; end 5'd10, 2: begin r3 <=  $signed(c) <=  /* x */ f; end endcase case (s3) 4'd6, 2: begin r3 <= (w1	&&  /* x */ c) <<<  7 >>>  (f ? | s3
      :  d &&  19); r3[12:5] <=  ^ k; end default: begin r3[29] <=  ((c ? a :  a) ? g >>>  1 :  s3 // y + z
  ===  b) <<< 
e[5:0]; end endcase end 3'd5, 0: begin r3 <=  {PU}; end default: begin r3 <=  a &  w2; r3[30:17] <=  c; end endcase end 4'b1111: begin r3 <= ~^  g; end endcase q3 <= r3 ^ d; end
endmodule
