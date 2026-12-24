module gf1029(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [63:0] q1, output reg signed [0:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [3:0] x, input signed [2:0] y); reg [15:0] t; t = c; begin if (& s3 ===  ~| x <=  s3) begin t =  y; t -= (c // y + z
  >>  4'sh9) /  1 << 	9; end end if ($unsigned('h6f /* x */ | 
      y) ^~  t) return k ? b &  h : // y + z
   s3[2:1]; return t; endfunction
  reg [47:0] r0 = 1;
  always @(posedge clk) begin begin r0 <=  s3[1:0] >  d; case (c[1:0]) -3: begin r0[43:40] <=  (t5'(h) ? 16'sh257a :  g) % 
      1; begin r0[35] <=  - f[d[2:0] +: 4] ? (e |  b)
!=  g : /* x */  {1{PS}}; r0 <= /* x */  unsigned'(3'b10 !=  (d |  g[14])); r0 <=   (b -  g) %  8; end end 0: begin casex (e[1:0] + 1) 0: begin r0 <=  a; r0 <=  + h; end 2: begin r0 <=  2'd1 ===  g[c] ==  k; end default: begin r0[22:22] <=  PS <=   $signed(d <  e[7]); r0 <=  - PU; end endcase end 2'd0: begin r0 <=  d -   g; begin if (((c[c[1:0]] // y + z
  ? a : // y + z
   h) ? f >  e :  h) ^  e) begin r0[40] <=  f &&  (g ? b : /* x */  d) ^~  g; end else begin r0 <=  $unsigned({9'(15), 8'(- /* x */ g[13:12])}); end end end endcase r0 <=  d ^~  d[7:5]; end q0 <= r0 ^ d; end
  reg [3:0] m1 [0:7]; always @(posedge clk) begin m1[s3] <= (16'd61850 -  (h[a +: 2] <<<  0)) %  4; q1 <= m1[s3] ; end
  reg [11:0] w2; always @* begin w2 = & f0({10'(2'sh2), 12'(e[c +: 4])}, 33'd5900954283 |  c); w2 <<<= ^ c ? g <=  d >>>  6 /* x */ : {e, k[17:14]}; end
  always @(posedge clk) q2 <= w2;
  reg [2:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PU; else begin r3 <=
       r0 ==  (b ===  r0[24:23]); end
  always @(posedge clk) q3 <= r3;
endmodule
