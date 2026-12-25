module t(input clk, input [4:0] i, output reg y1, y2, y3, y4);
  reg c, a, b, d, e;
  always @(posedge clk) begin {c, a, b, d, e} <= i;
    y1 <= a & c; y2 <= c ? b : d; y3 <= e & c; y4 <= c ? d : b; end
endmodule
