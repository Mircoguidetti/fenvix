module q(input clk, input a, input [3:0] x, output [3:0] o0);
  reg [3:0] n = 4'd9;
  always @(posedge clk) if (a) n[1:0] <= x[1:0];
  assign o0 = n;
endmodule
