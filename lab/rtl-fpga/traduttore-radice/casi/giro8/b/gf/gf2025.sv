module gf2025(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [63:0] q1, output reg [63:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input [2:0] y); reg signed [4:0] t; t = (g ? c :  a)
      ^~  ~& b; case (d[7:5]) default: begin case ({a, b}) default ; -1: begin begin if (y[1:0]) begin t[1] =  f	>=  ! (4'b101 %  5'd9); t =  ({s3, 8'(k), k} ? e >>>  7 :  1) >=  (d  ===  (b !=  e)); end else begin t =  (b ^~  (e[7:0] |  f)) %  5; end end t =  (s3 <  {y, PS}) <<<  8; end 2'd1: begin t[4:3] =  f ||  s3 &  $unsigned(f); end endcase t <<= f; end -2: begin begin if (c[c[1:0]] -  a <<<  0) begin t =  ^ 20'(b) ||  a == 
x; t = // y + z
   c
      ===  (2'sh2 ^  d); end end casez (d[7:5]) 3'b00?: begin case (e[1:0] + 1) 1: begin t =  d[7:6] <<  t[4:2] +  f |  (e > 	g) -  d[6:6]; end default ; endcase t[2] -= k
&  e; end default: begin case (c) 4: begin t =
       $unsigned(h +  (s3 &&  t)); t[4:4] =  f  ? | c :  k; end 4'd5: begin t =  'h6; t += {h}; end 5'd19, 2: begin t =  (c // y + z
  ==  s3[2:2]) >=  & k <  (16'd9157 ==  32'sh8ac4a618); end 4'd13: begin t[3:0] =  {h[g[4:0]], b} |  {PS, 5'(t)}; t >>>= ~& 12 <<<  4; end default: begin t =  {e[5:1], 5'('h2d5892bc >>>  f &&  + s3[0]), 8'(a ==  /* x */ $unsigned(g))}; end endcase end endcase end 4'd7, 1: begin t[2] =  '0; end 4'd10, 0: begin t >>>= (h[29:25] ? b :  e[d[7:5]]) <<  6; end 6: begin t[3:0] =  h; end endcase f0 = $signed($unsigned(k)) +  // y + z
  e; endfunction
  logic [0:0] r0;
  always @(posedge clk) begin r0 <=  e; q0 <= r0 ^ d; end
  reg signed [11:0] r1 = 0;
  always @(posedge clk) begin r1[7:5] <=  (g ? e <<<  0 :  8'd191) <  (s3 >=  5'd13 !=  g[15:15]); q1 <= r1 ; end
  logic [7:0] r2 = 1;
  always @(posedge clk) begin r2[d[1:0] +: 4] <=  s3 ? r0 /* x */ :  c != 	8'sh9d ? d[4] :  | a; q2 <= r2 + 1; end
  logic signed [32:0] r3 = 1;
  always @(posedge clk) begin r3 <=  d ^~  | k[38]; q3 <= r3 ; end
endmodule
