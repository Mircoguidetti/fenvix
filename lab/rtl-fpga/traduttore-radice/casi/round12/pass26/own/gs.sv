module gs(input clk, input [3:0] c, input [7:0] d, input signed [2:0] s3, input [31:0] h, output reg [3:0] q2, output [11:0] o, output e0, e1, output [2:0] e2, e3);
  wire [19:0] w0 = h;
  logic [11:0] w2; always_comb begin w2 = d[5:4] -  c; w2[d[1:0] +: 2] =  (d  ? c[0] :  w0) ===  {2'(8'shff)} ~^  s3; end
  always @(posedge clk) q2 <= w2;
  assign o = w2, e0 = (d ? c[0] : w0) === {2'(8'shff)}, e1 = (d ? c[0] : w0) === 2'b11, e2 = 1'b0 ~^ s3, e3 = (c === 4'd3) ~^ s3;
endmodule
