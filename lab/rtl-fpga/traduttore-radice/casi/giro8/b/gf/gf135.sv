module gf135(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg signed [31:0] q1, output reg [63:0] q2, output reg [12:0] q3, output reg signed [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [10:0] x, input [2:0] y); reg [15:0] t; t = + e; t =  {3{PS}}; f0 = 17 |  (3'sh6 <=  e) >>>  8; endfunction
  function automatic signed [7:0] f1(input signed [7:0] x, input signed [2:0] y); reg [8:0] t; t = ~| 33'sh2ca0862 -  d>  t>>  4; t =  ! (e ^~   x[s3]); case (c) 7: begin t =  d[7:2] ==  f; end endcase t ^= (4'sh5 ? 16'b1111000010010000 /  8 :
 {h}) ^  h !=  d[c +: 4] ==  d >>>  1; f1 = ^ ({e, y, y[2:1]}  +  b); endfunction
  t5 r0;
  always @(posedge clk) begin r0 <=  $unsigned(!
      k); q0 <= r0 + 1; end
  reg [15:0] m1 [0:7]; always @(posedge clk) begin m1[s3][7:0] <= d[7:7] <<  /* x */ 0; q1 <= m1[c[2:0]] >>> 1; end
  byte unsigned r2;
  always @(posedge clk) begin r2 <=  '0 ~^ 
e ||  e
%  8; q2 <= r2 + 1; end
  reg [11:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PU; else case (c)  -2: begin begin r3 <=  g <=   c ? d :  e >=  ~& 8'd113; begin if (c[c[1:0]] &&  $signed(e)) begin r3 <=  {s3, 5'(c)}<  g	<= d; end else begin r3 <=  f0(32'b1100100011100111100011011001000, - a); end end r3 <=  ~^ (e /  4'sd5) ~^  k; end end endcase
  always @(posedge clk) q3 <= r3;
  logic signed [31:0] r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= 0; else begin r4 <=  (| c	>=  {PU})  >>  ((g ? k[36:24] :  b) <<  7); r4 <=  $signed(PS); end
  always @(posedge clk) q4 <= r4;
endmodule
