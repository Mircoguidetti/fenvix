module cnt(input clk, input rst, output reg [31:0] q, output hit);
  always @(posedge clk or posedge rst) if (rst) q <= 0; else q <= q + 1;
  assign hit = q == 32'h12345678;
endmodule
