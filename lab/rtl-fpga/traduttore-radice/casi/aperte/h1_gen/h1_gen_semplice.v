module q(input clk, input [3:0] x, output [3:0] o0);
  genvar i;
  wire [3:0] c [0:4];
  generate for (i = 0; i < 4; i = i + 1) begin : f
    reg [3:0] k;
    always @(posedge clk) k <= x + i;
  end endgenerate
  assign o0 = f[0].k ^ f[1].k ^ f[2].k ^ f[3].k;
endmodule
