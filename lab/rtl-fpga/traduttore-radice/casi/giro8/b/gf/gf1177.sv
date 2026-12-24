module gf1177(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [32:0] q1, output reg signed [63:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [7:0] x, input signed [7:0] y); reg [15:0] t; t = e[0:0] ==  (e[7:5] /  1 ||  y[d[2:0] +: 1]); t =  (c[3] |  15 ? ! PI :  a ^~  k[c +: 2]) >>  3; begin t =  c <  (c[c[1:0]] !=  x) &  {x, s3}; end t =  {a}; f0 = ~| ((y >>  f) %  8); endfunction
  logic signed [31:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else begin if (20'(f0(e[a +: 2], 2'sh2 ^  /* x */ c))) begin r0 <=  unsigned'(5'd9); begin case (e[1:0] + 1) default: begin r0 <=  b; end 1: begin r0[31:28] <=  {h, e, PU} ^  e +  c ==  d; r0 <=  e; end endcase begin if (h[19:16]) begin r0[28] <=  ! (s3 <= a); end end begin r0 <=   ! a <<<  5 ^  a >=  c[3:3]; end end end else begin begin r0 <=  e[7:7]; r0 <=  c[3:3]; case (s3) 4'd4, 2: begin r0 <=  (e[c[2:0]] <<  5 ? 9 :  3'sh7 |  c) ? a :   byte'(e) >>  3; end 4'd10, 1: begin r0 <=
 {PU}; end -1: begin r0 <=  d	||  a; r0 <=  ~| 1'sh0 ==  k ? a &&  a :  f !=  s3; end 4'd15, 1: begin r0 <=  (a >  (f ~^ 
      PS))  <<<  6; end default ; endcase end end end
  always @(posedge clk) q0 <= r0;
  logic signed [30:0] r1;
  always @(posedge clk) begin begin if (f0(a, a <  h ===  ! f)) begin r1[d[1:0] +: 3] <=  9 ===  b <  k[c +: 3]; end else begin begin r1 <=  r0; end end end q1 <= r1 ^ d; end
  logic signed [47:0] r2 = 1;
  always @(posedge clk) begin begin if (h <  a) begin r2 <=  b |  32'shff53d0b /* x */ <  h != b; end end q2 <= r2 + 1; end
  always @(posedge clk) begin : b3 automatic logic [31:0] t3_0 = e /  8; automatic byte t3_1 = g; automatic bit [5:0] t3_2 = a; t3_0 *= 9'd308	? e[s3] :  & (r1 ? a :  g); t3_2[0:0] =  (t3_1 |  s3) /* x */ <  a; q3 <= 7  == 	r0 ; end
endmodule
