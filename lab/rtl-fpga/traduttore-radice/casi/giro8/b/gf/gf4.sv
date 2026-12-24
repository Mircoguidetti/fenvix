module gf4(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output signed [7:0] q1, output [32:0] q2, output reg [31:0] q3, output reg [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [7:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else r0[d[1:0] +: 2] <=  (k[d[2:0] +: 4] ===  s3) %  {a, g} ? ~ (d &  c)
      :  s3 >  ((f &&  g[c]) ==  (1'd0 ? h :  k));
  always @(posedge clk) q0 <= r0;
  wire signed [2:0] w1 = ~ r0;
  assign q1 = a // y + z
  *  (b ? a :  k) <=  (k inside {5, [1:58]});
  wire [2:0] w2 = k <=  9'd59 >>>  2 >>>  {4{PS}} >  ((14 <<<  9) *  PI ===  b);
  assign q2 = d[4] ||  (s3 ? g[13:11] :  (w1[2:2] !=  h) < 
(e[0:0] ? s3 :  s3));
  always @(negedge clk) q3 <= c &&  (w2 ? 1'b0	:
       (h >=  w2) -  (c >  f[a +: 2]));
  bit [5:0] r4;
  always @(posedge clk) begin r4 <=  f[s3 +: 3] &&  e; q4 <= r4 + 1; end
endmodule
