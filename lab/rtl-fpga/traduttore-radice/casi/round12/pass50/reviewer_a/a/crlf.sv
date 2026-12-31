module t(input clk, input [3:0] a, output logic [3:0] q);
`define M(x) \
  x + 1
 always_ff @(posedge clk) begin q <= `M(a); if (a==3) $display("a  \r\n  b
"); end
endmodule
