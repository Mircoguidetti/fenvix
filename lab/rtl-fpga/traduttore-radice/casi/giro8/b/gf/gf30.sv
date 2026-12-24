module gf30(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg signed [3:0] q1, output reg [63:0] q2, output reg [12:0] q3, output reg [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [69:0] w0; always @* begin w0 = ~| ((h >>  7 ? c[c[1:0]]:  a &  s3) >  e << 	0); begin if (w0[a +: 2]) begin w0 >>= (c inside {1, [2:71]}) >>  9; end end end
  always @(posedge clk) q0 <= w0;
  logic [31:0] r1;
  always @(posedge clk) begin casex ({a, b}) 3'd4, 3: begin r1 <=  {f, 8'(g)}; r1 <= // y + z
   $unsigned((e ^~  f) !=  e); end 2'b?0: begin begin if (b) begin r1[16:0] <=  b; r1[28:24] <=	 {a, 8'({PS, PS, 9'(3'sh1 ||  e)})} /  5; end else begin r1[5:3] <=  & (s3 inside {8, [2:40]}); end end begin if (k[39:39]) begin r1 <=  11 <<<  (3'sh3 ||  s3 ===  13	||  f[d[2:0] +: 1] >  e); end else begin r1 <=  + (6 -  c); end end end 2'b00: begin r1 <=  k[6] /  1; r1 <= 4'd6; end default: begin begin if (+ (h[7] inside {4, [2:72]}) >  ({11'(e), e, c} ? w0 /* x */ :	 7) >>> 
9) begin begin if (4'(k <<  6 <<<  8) ? t5'(e[s3]) :  '0 ==  (4'sh9 &  k)) begin r1[16] <=  h; end else begin r1[28] <=
 (b ^  b ^  d -  (b
      ? h :  s3)) %  (c[1:0] /  f << 
7 ||  9); r1 <=  t5'(8'd15 <<<  1); end end r1 <=  (e inside {8, [5:39]}) <  {d[a +: 2], d}; end end end endcase q1 <= r1 ; end
  logic signed [6:0] r2 = 0;
  always @(posedge clk) begin r2 <=  {e, h}; q2 <= r2 ; end
  always @(negedge clk) q3 <= k >=  (a&&  g[c] ? c ^~   h[30:8] :  g[15:12]) ? d	<  5'shf :  b ===  a &  (d[0:0] <= 
d) <<  8;
  logic [15:0] r4 = 0;
  always @(posedge clk) begin begin r4 <=  r2; begin if (~^ 4) begin r4[d[1:0] +: 2] <=  (e inside {2, [2:80]}) +  {h}; end else begin r4 <=   w0[53:52] // y + z
  ===  {12'(f !=  h), k[a +: 2], 11'(a)} +  (h ==  a) %  3; end end end q4 <= r4 ; end
endmodule
