module cntk(input clk, input rst, input en, output reg l, output [31:0] o, output hit);
  reg [31:0] q;
  always @* if (!clk) l = en;
  wire gc = clk & l;
  always @(posedge gc or posedge rst) if (rst) q <= 0; else q <= q + 1;
  assign hit = q == 32'h12345678; assign o = q ^ 1;
endmodule
