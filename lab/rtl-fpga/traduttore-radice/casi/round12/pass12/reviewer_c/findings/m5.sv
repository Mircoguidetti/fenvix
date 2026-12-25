module m5(input clk, input we, input [3:0] be, input [15:0] a, input [31:0] d, output logic [31:0] q);
  // an ordinary memory of 64K x 32 with byte enables, cleared by an initial in two loops
  logic [31:0] m [65536]; integer i;
  initial begin for (i = 0; i < 65536; i = i + 1) m[i] = 32'd0; q = 0; end
  always @(posedge clk) begin if (we) for (i = 0; i < 4; i = i + 1) if (be[i]) m[a][8*i +: 8] <= d[8*i +: 8]; q <= m[a]; end
endmodule
