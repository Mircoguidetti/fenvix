module z4(input clk, input [7:0] d, output logic [15:0] o);
  logic [15:0] v;
  always @(posedge clk) v[7:0] = v[7:0] + d;
  always @(posedge clk) v[15:8] = v[15:8] ^ d;
  assign o = v;
endmodule
