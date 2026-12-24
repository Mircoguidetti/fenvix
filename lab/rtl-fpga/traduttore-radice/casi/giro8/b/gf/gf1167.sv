module gf1167(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [32:0] q1, output signed [7:0] q2, output reg signed [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input [2:0] y); reg signed [4:0] t; t = h^~ 
      (c /* x */ |  c); t[3:2] = /* x */  (-  b ? d :  h[15]) |  9'd428; f0 = e[7:7]; endfunction
  reg [6:0] r0;
  always @(posedge clk) begin r0 <=  (4'sh0 &&  e[d[7:5]]) !=  d ^~  h
      &  s3; q0 <= r0 ; end
  integer r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PS; else casez (e[1:0] + 1) 2: begin r1 <=  PU; begin if ({11'(r0)}) begin casex ({a, b}) default: begin r1[15] <=  f
      &  (r0 &&  k) >>> 	c; r1 <=  a <<<  b; end 3: begin r1 <=  ~| // y + z
  '0 ? f[10:9] /* x */ <=  k :  +
      k; r1 <=  ((c ||  h[2]) ===  g[d[3:0]])
      * 	(c ? a <=  e :  33'sh12f4b96c2); end 2'b10: begin r1[27:13] <=  & (!
f[s3 +: 2]) <=  (8'sh32 /* x */ <  b); r1 <=  k ? d :
 b ? h[d[4:0]] ||  a :
       4'd1; end endcase end else begin case (c) 5'd13, 1: begin r1 <=  a <<  1; end 5'd16, 1: begin r1 <=  (s3 >>>  // y + z
  8) +  g; end default: begin r1 <=  b -  (r0 ==  (r0[6:5]	^~  s3)); r1[6] <=  b	? PN
^  r0 >  r0 :  f /  2; end endcase r1 <=  f[10:2]; end end end endcase
  always @(posedge clk) q1 <= r1;
  wire [19:0] w2 = $signed(r0[1:0]) <<<  6;
  assign q2 = (f ? 3'b101 // y + z
  ? r1 :  d :  {h}) /* x */ ==  d <=  $unsigned(r0);
  t5 r3;
  always @(posedge clk) begin r3 <= // y + z
   ($unsigned(4) >  {h, PU, PS}) <<<  5; q3 <= r3 + 1; end
endmodule
