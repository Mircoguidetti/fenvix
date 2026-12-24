module gf1068(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [7:0] q0, output signed [3:0] q1, output reg signed [63:0] q2, output [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [7:0] x, input [7:0] y); reg [15:0] t; t = t5'(PN) ^~  a +  k[27:25] ? s3 :  {PS}; begin t =  (s3 ~^ 
h) *  a; t[3] <<= (k-  k[26:4] ~^  int'(2'b0)) ==  e[c +: 1]; t =  - /* x */ ((f <=  8'd69) <<<  7); end if (b /  3) return c; return t; endfunction
  function automatic [7:0] f1(input [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = $unsigned(k[a +: 3]) ~^  (c[3:2] ? k :  a) |  {d, k}; t =  a; f1 = h >=  k ? s3:  x % 
      2 +  c * 
g; endfunction
  wire [2:0] w0 = {e[a +: 1]};
  assign q0 = +  (16'd52089 <<  9>  (e <=   a));
  wire [19:0] w1 = g;
  assign q1 = b /  3'sd2;
  int r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else r2[14:7] <=  ~^ (b >= ~| d);
  always @(posedge clk) q2 <= r2;
  wire [7:0] w3 = $unsigned('h7101f3c1) ? c[2] /  4'sd5 :  c >>  9 <   unsigned'(w1[17:6]);
  assign q3 = $unsigned(4);
endmodule
