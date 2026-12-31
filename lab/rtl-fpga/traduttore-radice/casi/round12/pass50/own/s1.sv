module s1 (input clk, we, input [1:0] a, input [7:0] d, output reg [7:0] y, z, w, v);
  reg [7:0] r [0:3]; always @(posedge clk) if (we) r[a] <= d;
  always @(r[0] or r[1]) y = r[0] ^ r[1];
  always @(r[0] or r[1]) z = r[0] ^ r[2];
  always @(r[a]) w = r[a];
  always @(d[3:0]) v = d;
endmodule
