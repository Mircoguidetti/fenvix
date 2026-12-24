module gf1130(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg [32:0] q1, output reg [32:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input [7:0] y); reg [8:0] t; t = ! (h[28] <<< 
7); t =  33'd6460800738 >>>  9 >>  7 ~^  k; t =  ((g |  a) <  d) %  4'sd5; t[5:4] =  ~^ {t, f}  &&  16 >=  t[6:1]; if ({2{d[5:4]}}) return $unsigned(a !=  k); return t; endfunction
  reg [11:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else begin if (c) begin r0 <=  16'sh83e0 ===  g[15:15] *  'h2d6fd24e; r0[0:0] <= // y + z
   9'(1); end end
  always @(posedge clk) q0 <= r0;
  logic [0:0] r1;
  always @(posedge clk) begin begin if (b ^~  $unsigned({PU, h[23:18], h})) begin begin if ({1{c}}) begin r1 <=  b ===  h[4]; end else begin r1 <=  r0 ^~  s3; r1 <=  a ^  r0[1]; end end end end q1 <= r1 ; end
  always @(negedge clk) q2 <= b ? ~| r1 :	 r0[10:8];
  logic signed [15:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 92; else r3 <=  d
<<  8;
  always @(posedge clk) q3 <= r3;
endmodule
