module q(input clk, input we, input [3:0] a, input [7:0] x, output [7:0] o0);
  genvar i;
  generate for (i = 0; i < 2; i = i + 1) begin : f
    reg [7:0] m [0:15];
    always @(posedge clk) if (we) m[a] <= x + i;
  end endgenerate
  assign o0 = f[0].m[a] ^ f[1].m[a];
endmodule
