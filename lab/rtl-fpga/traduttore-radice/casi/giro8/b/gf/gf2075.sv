module gf2075(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [32:0] q1, output reg [0:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [69:0] r0;
  always @(posedge clk) begin casex ({a, b}) 2'b10: begin begin if (e <<  g /* x */ <<<  4'd14) begin r0[41] <=  k /* x */ ? s3 ^~  'h4 :  (f >=  c) >>>  k; end else begin r0[64:32] <=  ~^ e; end end r0 <=  h[6] ? ~ d :  33'shc8eb145d >>  4; end 2'b00: begin r0 <=  ({s3, b, c[3]} ? ~| a :  h[26:6] >>  b) >>>  9; end 7: begin r0 <=  k // y + z
  <= d >  (c !=  k[16]
      |  d); r0[60:22] <=  '0 >  b *  a; end 2'b00: begin r0[61:15] <=  '1 >>  2; r0 <=  13 &  b; end default: begin begin if (e >=  1'sh1 >  b) begin r0 <=
       (s3[2:2] ==  b) >=  1'b0 <=  4; begin r0 <=  ({f, g} ? b
      :  !
d) ^~  e; r0[68:15] <=  ~| (! (k-  b)); r0 <=  h
!= 
      (f ===  b); end end else begin r0 <=	 c; r0[69:67] <=  !
      $unsigned(8'sh9d); end end begin if (t5'(2) &  k[a +: 3] <  b ||  a) begin begin r0 <=  4'(c) ~^  1'b0; r0[18] <= a; r0 <=  (c !=  k[38:37]) >  (h ^~  $unsigned(s3)); end end end end endcase q0 <= r0 + 1; end
  reg signed [30:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1 <=  byte'({b, k});
  always @(posedge clk) q1 <= r1;
  int unsigned r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else r2[18] <=  g ~^  b ? $signed(g) :  a % 5;
  always @(posedge clk) q2 <= r2;
  reg [47:0] r3;
  always @(posedge clk) begin casex (c) 5'd25, 2: begin r3[24:22] <=  ~& (s3 <=  f <=  b); begin if (e &&   f[0]) begin r3[46:38] <=  ^ 2'sh2; end else begin casex (c) 4'b1x10: begin r3[20:13] <=  f ^~  + a; r3 <=  b - (^	r0[58] >=  r2[28:11]); end 4'b1x?0: begin r3 <=  (f ==  a && 
      c) == 	'0; end default: begin r3 <=  ((c ? s3 :  15) !=  r2)	<<  0; end endcase r3[45:40] <= /* x */  {s3, b} <  {g, PU, g}; end end end default: begin r3 <=  ~& e; end endcase q3 <= r3 ; end
endmodule
