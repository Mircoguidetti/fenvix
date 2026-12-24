module w2(input clk, input [71:0] d, input [2:0] n, output reg [71:0] q);
  // while loop, whole shift each round of <=: last one wins
  integer i;
  always @(posedge clk) begin i = 0; while (i < n) begin q <= {q[70:0], d[i]}; i = i + 1; end end
endmodule
