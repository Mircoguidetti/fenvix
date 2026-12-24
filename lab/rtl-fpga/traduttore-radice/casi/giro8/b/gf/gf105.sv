module gf105(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output [12:0] q1, output reg [12:0] q2, output reg [32:0] q3, output reg [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  bit [5:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else r0[0] <=  e;
  always @(posedge clk) q0 <= r0;
  wire [19:0] w1 = (d *  h &&  (e ||  8'sh4f))  &  d[2:0];
  assign q1 = c ~^ 
b
      ? f[10:10] :  (1'sh1  >  s3) -  $unsigned(h[c +: 3]);
  int unsigned r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else r2 <=  2'b0;
  always @(posedge clk) q2 <= r2;
  logic signed [11:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else r3 <=   k +  (b ==  w1[3:2]) >=  b %  2 >>  w1;
  always @(posedge clk) q3 <= r3;
  logic [11:0] w4; always @(*) begin w4 = +	(g ^  (w1[a +: 4] ^  e[c[2:0]])); w4[9:7] =  {PU}; case (e[1:0] + 1) 3: begin w4 =
       b <<<  a; end 1: begin w4 >>= f *  (g  <<<  (d ? h[24:6] :  2)); end 4: begin w4[7] |= 15 &  h; begin if (b -  (g
? r0[1:1] ? a :  k :  s3)) begin begin if (~ // y + z
  (~ (a ? w4 /* x */ :  e[s3]))) begin w4 += | e <=  (- r0 ? h[d[4:0]] *  h :  PU); w4 =  c[c[1:0]]; end else begin w4 =  {3{f}} ? d ? 3'd2 &  16'd23262 :  w4 :  k[10:4]; end end w4 += (h |  w4) %  4; end else begin w4 <<= {a, 12'({PU})}; begin if ((f ? 10 :  9) ~^  f) begin w4[11:7] ^= d; w4 =  s3 | 
b; end end end end end default: begin case ({a, b}) -1: begin w4 =  $unsigned(r0); end 5: begin w4 =  ^ {PS, a}; end default: begin begin if ({11'(f[12:12]), 8'(r0[1]), e}) begin w4 += (k !=  s3[2:2]) +  ((r0 ~^  // y + z
  b) >>  4); end end end endcase casez (c[1:0]) 2'b00: begin begin if (t5'(h) %  5) begin w4[11:9] =  ! (s3 <<  6)
<  h[g[4:0]] +  ~ h; w4 |= 17 ^  {PS}; end end end 3'd5, 1: begin w4[c[1:0] +: 1] =  (8 ? r0 %   5'd9 :  'h20bfa4c2 ? a
:  h[g[4:0]]) -  ~& g; begin if (unsigned'(e) ? a // y + z
  :  g +  (s3	~^  r3)) begin w4[10:6] =  h[a +: 1] ? e :  (w1 |  h[2]) >>  1; end end end 2'b1?: begin begin if ({3{k}}) begin w4[8:8] =  d[c[2:0]] <  ((c[1] ? 18 : b) &  d[c[2:0]] >  r3[d[2:0] +: 1]); end end end default: begin w4 >>>= r2[d[4:0]]; end endcase end endcase end
  always @(posedge clk) q4 <= w4;
endmodule
