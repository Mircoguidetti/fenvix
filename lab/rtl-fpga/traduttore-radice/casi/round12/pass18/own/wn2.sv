module wn2(input clk, input [31:0] rng, input [8:0] lsb, output [3:0] c1, output [32:0] s33, output [63:0] s64, output [30:0] s31, output s1);
  logic [15:0][31:0] lut = '0; logic [3:0] start = 0; logic [511:0] data = 0;
  assign c1 = 4'(lut[4'(lut[4'(lut[4'(lut[4'(lut[4'(lut[4'(lut[4'(lut[start])])])])])])])]);
  always @(posedge clk) begin lut <= {lut[14:0], rng}; start <= rng[3:0]; data <= {data[479:0], ~rng}; end
  assign s33 = data[lsb+:33], s64 = data[lsb+:64], s31 = data[lsb+:31], s1 = data[lsb+:1];
endmodule
