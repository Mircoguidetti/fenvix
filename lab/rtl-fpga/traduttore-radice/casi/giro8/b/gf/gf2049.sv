module gf2049(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg signed [7:0] q1, output [32:0] q2, output [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  bit [5:0] w0; always @(*) begin w0 = g +  ! k; w0 *= a <=  a ? t5'(e[6]) <=  {PS, g, 2'(h)}
      :  e; w0[1:0] -= ! c; end
  always @(posedge clk) q0 <= w0;
  always @(posedge clk) begin : b1 automatic logic signed [31:0] t1_0 = e[7:6]; begin if (f
      ||  (1'b0 ||  h)) begin begin if (signed'((h[8] /* x */ |  w0) % 2)) begin t1_0 >>>= ~& b // y + z
  >=  (PS	^ 
f); t1_0[29:27] =  e[c +: 3] &  d[5:5]; end else begin casex (c[1:0]) 3'd6, 1: begin t1_0 =  h[31:31] >=  b; t1_0 &= w0 ~^  w0 !=  h[31]; end -1: begin t1_0[4:2] =  $unsigned(d); t1_0[23:19] &= t1_0 >>  /* x */ ((s3 &&  /* x */ g[7]) >  f[6:4]); end default ; endcase casez (e[1:0] + 1) 3: begin t1_0 ^= k >>>  8; t1_0[16:4] >>>= s3 ||  h[24:2] ? h :  2'd1; end 3: begin t1_0 += (h <<<  4) -  ~| a >>  g; t1_0 =  b; end 3: begin t1_0 += (f[8:6] +   '0) %  7%  4'sd5; t1_0[29:29] =  f /  5; end 3: begin t1_0 <<<= {9'(d[7]), 4'(8)} << 
0; t1_0 <<<= s3[0:0]
      <<< 
0 &  (8'd49 ||  t1_0 *  /* x */ 1'b0); end default: begin t1_0[27:27] >>= t1_0[25:24]; end endcase end end end end t1_0 =  {c, w0, f} >>>  5; q1 <= ! (w0
      ? h :  k[c +: 1]) |  b ; end
  wire signed [2:0] w2 = w0 ===  (15 ~^  3'd2) ? e :  {c};
  assign q2 = - 20'(f[a +: 3]);
  wire signed [19:0] w3 = 4'sh4
      &&  b >=  k[38:38] ||  e /  16 /  3;
  assign q3 = e[c[2:0]] >  (d[6:6] ||  a <  w0[2:2]);
endmodule
