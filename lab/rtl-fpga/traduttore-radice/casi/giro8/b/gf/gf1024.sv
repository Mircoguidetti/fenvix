module gf1024(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [63:0] q1, output reg [32:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [3:0] x, input [7:0] y); reg [8:0] t; t = y	+  c ==  15 ||  (y ==  b) >>>  4; t[d[1:0] +: 1] =  PS <<<   ((s3 ||  k) ==   b
      >  s3); f0 = b ==  (h ? 4 *  e :  x &&  y); endfunction
  function automatic signed [9:0] f1(input [3:0] x, input signed [2:0] y); reg [15:0] t; t = ((c[c[1:0]] >>>  5) -  f) %  3'sd2; casex (c[1:0]) default: begin begin if (f) begin t[7:5] =  g; end end t >>>= c; end 2: begin t[14:3] =  20'(e[7:7] &&  s3[2:1]); t[10] =  33'b10011000101110101101100110011000 <<<  7; end 2'b1x: begin t =  17 ==  t &  '0 !=  e; case (c) 4: begin begin t =  (f ||  x % 2) ===  2'b1; end begin t >>>= (~| f ===  {2'(d), f[3]}) <  (1'd0
      | {c, PU}); t[12:9] <<<= ^ (k /  1); end end 4'd6: begin begin t[5:2] *= ($signed(b) ===  (h[16] ==  y)) -  y; t =  {e}; end t[1:0] &= a; end -3: begin t[c[1:0] +: 4] =  y &  {6'(b)}; begin if (c // y + z
  &&  x) begin t[c[1:0] +: 2] >>= s3 ^  32'shd9bf60e9; t =  & $unsigned(e[6:6]); end else begin t =  (h ^~  f)
      ===  t >>>  5; end end end 3: begin t &= k	>=  b ? {2{PS}}
      :  g; end endcase end endcase t[c[1:0] +: 2] =  f[9:3] *  - // y + z
  b; f1 = a ==  s3[2:1]; endfunction
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = 8 ? (h <  b) -  '0 :  f0(b, b) ? 10 :  d[6]; automatic integer t0_1 = ! a; t0_0[0] =   {d[d[7:5]], PU}; t0_1 =  {h, PS}; q0 <= d[4:4] ~^  ! e ; end
  always @(posedge clk) begin : b1 automatic shortint t1_0 = a ? e:  e *  // y + z
  h ^  k; automatic logic signed [6:0] t1_1 = b ? h :  ~| s3; automatic logic [3:0] t1_2 = 19 ||  f <<<  2 |  c >= f; t1_2 *= c ? (t1_1[2:1] ^~  t1_1[3:2]) /   7 :	 e; begin t1_1[5:5] =  b !=  2 ===  s3; case (c[1:0]) 3'd5, 0: begin begin t1_2 =  'hed; t1_0[13:10] >>>= b <<<  e[3]; end t1_1 <<<= s3[1:1]; end 5: begin begin if (e[d[7:5]] ^  d ^  a ^~  ~ h[18]) begin t1_1[5:4] *= f[10:10] <<<  5; end else begin t1_2 *= s3 &&  (t1_2 ? 4'sh3 ^~  c :  32'sh2835b71d); t1_0 =  {c, PU} ~^  {2{9'(s3)}}; end end t1_1 =  e[c[2:0]] ==  t1_2; end -3: begin t1_1 =   t5'(t1_1[6:6]); end -1: begin begin if ({PS, 5'(| ('1+  /* x */ d)), f}) begin t1_2 >>= t1_0; t1_1 =  s3 ||  | g[d[3:0]]
===  /* x */ c; end else begin t1_0 <<<= t1_1[5:1] /  // y + z
  1 ^~  (e ~^  h) *   f; t1_0 =  k |  t1_1; end end end default ; endcase begin if (+ PU -  {2{PS}}) begin begin if ((0 >=  t1_1[5:3] ? b :  11
      +  k) /* x */ <<  20'(b)) begin t1_1 &= h; end else begin t1_0[13] =	 k *  ($signed(e[d[2:0] +: 2])  & 
t1_0); t1_1[5:4] |= (k *  k[20:8] +  (s3 ||  9'b111111001)) *  (a <=  11); end end end else begin t1_2 >>= ~| k <<<  6 >=  b >>   0 <<<  7; end end end t1_1 =  ~ unsigned'(d); q1 <= g ; end
  always @(negedge clk) q2 <= a -  16'd46189 ===  a == (~^
h !=  h[10]);
  shortint r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else casez (e[1:0] + 1) 4: begin begin if (d ||  g |  a * 
      k) begin case (c) 5: begin r3[13:12] <=  f1(a, h) >>>  0 &  3'b100; end default: begin r3[c[1:0] +: 1] <=  & PN ? k :  b; end endcase end end r3[d[1:0] +: 1] <=  | c; end 4: begin r3 <=  f0(a, d) ==  a  &  (e +  g ^~  f == 
f); end 3: begin begin if ({2{3'(s3[1] /  16)}}) begin begin r3 <=  {d, k, c}; end end else begin case (e[1:0] + 1) 4: begin r3 <=  a; end default: begin r3[14:13] <=  byte'(a); r3[14:10] <=  a; end endcase end end r3[13] <=  int'(g) !=  /* x */ (b &  k) ||  g -  f; end endcase
  always @(posedge clk) q3 <= r3;
endmodule
