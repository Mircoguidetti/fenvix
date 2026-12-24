module gf1165(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [31:0] q1, output reg [63:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = (f >=  g <=  s3) -   d; automatic logic [32:0] t0_1 = $unsigned(d[3]); case (c[1:0]) 3'd7, 3: begin t0_1 = $unsigned(h) *  a; end -3: begin t0_1 =  (t0_1+  t0_0
      >>  /* x */ 8) -  b; t0_1[14] =  k ~^  t0_0[2:2]; end default ; endcase t0_0[2:2] += c; t0_0 -= {h, PU} <<  8; q0 <= e[s3] ; end
  always @(posedge clk) begin : b1 automatic byte t1_0 = {f}; automatic t5 t1_1 = (d ? b :  b)
*  k %  4; automatic t5 t1_2 = d; casez (c) 4'b0001: begin casex (d[7:5])  3'b11?: begin t1_0 =  (c[3] ~^  t1_1)
      -  (5'd27 >=  d); end 4'd4, 0: begin t1_1[4:4] ^= h <<  5; end endcase t1_2 =  (13 ||  t1_1 ? g >>  8 // y + z
  :  k) ? t1_2 :  f %  3; end 2: begin begin t1_2[4:1] =  {s3[2:1], PU, c}; end end default ; endcase begin if ({PU, 1'(b)} ^~  /* x */ ((a ? g :  4'd9) ? 33'b1101100010000000000111111100000 : g ~^  f)) begin casex (c) 4'd11: begin begin if (t1_0) begin t1_1 *= f -  d[3]; end end end default ; endcase t1_0 >>= $signed(t1_0) ===  h[16:16]; end else begin t1_1[4] =  - 32'd2520442577 ^  {PS, e, 4'(c)}; end end t1_0[1:1] =  g[12] <<<  (g !=  k) <<  0; t1_2 = // y + z
   2'b10 ^~  (b ^  a)/  2; q1 <= {t1_1} <=  10 ; end
  logic signed [47:0] r2 = 0;
  always @(posedge clk) begin r2 <=  a %  4; q2 <= r2 + 1; end
  logic [47:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else r3 <=  r2[37] +  ((r2 ? b :  c)
      ~^  h >>  d);
  always @(posedge clk) q3 <= r3;
endmodule
