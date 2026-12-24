module gaten(input clk, input rst, input en, output reg [31:0] q, output hit);
  reg l;
  always @* if (!clk) l = en;
  wire gc = clk & l;
  always @(posedge gc or negedge rst) if (!rst) q <= 0; else q <= q + 1;
  assign hit = q == 32'h12345678;
endmodule
