module gf2074(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg signed [0:0] q1, output reg [0:0] q2, output signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input [2:0] y); reg signed [8:0] t; t = b; begin if (c) begin t[0] =  k ? 2'sh1 :  {y} |  c; t = // y + z
   y; end else begin begin if (k <=  c[3:2]) begin begin if (b /  4'sd5 &&  c[2:2] ? $signed(h) ||  k <<  3 :	 s3) begin t |= d[4]  ===  a; t =  b; end else begin t[7] &= (a ? c[c[1:0]] /* x */ :  a) >>>  2 <=  (^ s3 <  (e |  // y + z
  t)); t <<<= c; end end casex (c[1:0]) 2'd2: begin t -= k ? d :  d[s3 +: 1]; end 2'b00: begin t[d[1:0] +: 4] *= ^ (PS >>>  7 !=  s3	>=  e); end default: begin t =  h *  - x; t =  (a +  // y + z
  c) *  b // y + z
  ^~  h >=  ! k; end endcase end end end end f0 = c[3:0] +  y[1:1]; endfunction
  logic [7:0] r0;
  always @(posedge clk) begin r0 <=  $unsigned(PU); q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic signed [3:0] t1_0 = r0; automatic logic [0:0] t1_1 = f0(c !=  h, f) // y + z
  ===  $unsigned(s3); automatic shortint t1_2 = d
<=  r0; begin if (r0) begin t1_0 =  | (t1_0 +  /* x */ (t1_2 +   PS)); end end t1_2[14:14] <<<= {r0, t1_1} /* x */ |  h[23]; q1 <= f0(t1_2 &  ! h, {e[6:0], 2'(4'd2)} >>  4) ; end
  reg signed [11:0] w2; always @* begin w2 = signed'(a); w2[0] =
       r0	/  4; end
  always @(posedge clk) q2 <= w2;
  wire [2:0] w3 = t5'(w2[a +: 1] &&  h) ===  e;
  assign q3 = r0 +  32'd2531322257 >>  0;
endmodule
