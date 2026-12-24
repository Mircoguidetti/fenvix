module gf25(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [12:0] q1, output reg [3:0] q2, output reg [32:0] q3, output reg signed [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= $signed(f) ? b :  e |  d;
  reg [3:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PU; else begin if (b !=  ((k[33:28] ~^  33'd3677094213 ^  // y + z
  3) &  g)) begin r1 <=   9'(~| {k, k}); end end
  always @(posedge clk) q1 <= r1;
  reg [15:0] m2 [0:7]; always @(posedge clk) begin if ((e <<  2 ? ^ 16'b100011101010111 :  h ? b :  ~| g) <<  9) m2[s3] <= {4{PS}} /  /* x */ (a  <=  f) +  {PU, d, a} ^~ (b ===  d) /  /* x */ 3 *  (-	f[a +: 2]!=   (a /* x */ |  h)); q2 <= m2[c[2:0]] ; end
  always @(negedge clk) q3 <= $signed(~| f[c +: 2] >=  {1'(g |  h)});
  reg signed [32:0] w4; always @* begin w4 = a -  k[20:17] ===  d[6] inside {2, [2:25]}; w4[d[1:0] +: 1] =  (d !=  s3) <<  3 ~^  b; casex (e[1:0] + 1) 3: begin case (c[1:0]) default: begin w4 |= (k ? w4 % 
3 :  ^ h)	< (+ k[19:12] >=  e) ~^  ~|b; end -3: begin w4 &= $unsigned('0 *  (h &&  s3)); w4 =  (b === 
      c) /  1; end endcase begin if (a) begin casez (c) default: begin w4[c[1:0] +: 2] =  {PS, a}; end 5'd17, 0: begin w4 =  (e &  k -  f) <=  c[1] >=  (f >> 
4 <<<  3) *  g; w4[29:0] &= g ==  e +  /* x */ f[c +: 2] >  b <=  k[36]; end endcase end end end 2: begin w4 <<= $signed({f} >>  2)
      ^~  a; end 1: begin begin if (| $signed(h[3:0] ? w4 :  b) |  14 &  (h &  e[5:0] ||  33'shf9a11cce)) begin begin if ($unsigned(d %  f[12:0])
* 
k[s3 +: 2] ? (a ===  g ^~  // y + z
  (w4 ~^  h[21:13])) !=  ! (b ? b :  w4) :  (h inside {9, [1:55]}) <  (a !=  c)) begin w4[28:11] =   4'd0 <<  ~ d ==  r1[3:3]; end else begin w4[23:18] >>= $unsigned(f ^ b)
      <  (c[1:1]<=  c) % 
33'd6601689847; end end w4 <<<= (c inside {6, [5:88]} ==  ((h
? r1 :  g) ? d : ~& f[a +: 3])) <=   b; end else begin w4 =	 {PU, PU}; w4 &= g &&  f; end end w4[16:7] =  b; end 0: begin begin if (~& r1[1:0] >=  f &&  h  >=  k	<<  6 ? ~ e :  32'shf6439bcf) begin case (c[1:0]) 3: begin w4 =  unsigned'(| w4[20:3])	/  16~^  f[6] *  $unsigned('1); w4[11] =  f !=  e[7:6]; end default ; endcase w4[14] =  a <<< 7; end end end default: begin w4 =  - h !=  h &&  ~^ ($signed(a) >>  0); w4 =  a ? r1 &  d &  w4 inside {2, [5:16]} : // y + z
   k
      ? ~ r1
      :  k; end endcase end
  always @(posedge clk) q4 <= w4;
endmodule
