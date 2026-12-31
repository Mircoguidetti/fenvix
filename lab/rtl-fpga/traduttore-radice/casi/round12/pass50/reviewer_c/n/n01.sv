module n01 (input clk, we, input [1:0] a, input [7:0] d, output reg [7:0] y);
  reg [7:0] r [0:3]; always @(posedge clk) if (we) r[a] <= d;
  always @(r[0] or r[1]) y = r[0] ^ r[1];
endmodule
