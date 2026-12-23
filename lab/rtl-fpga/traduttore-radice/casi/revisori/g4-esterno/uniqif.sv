module q(input clk, input [3:0] d, input [1:0] s, output [3:0] o);
  reg [3:0] a;
  always @(posedge clk) unique if (s==0) a <= d; else if (s==1) a <= ~d;
  assign o = a;
endmodule
