module t(input clk, input [2:0] a, input [7:0] d, output logic [7:0] y, z);
  logic [7:0] mem [8]; always_ff @(posedge clk) mem[a] <= d;
  wire [7:0] w = mem[a] & ~mem[a];
  always @(w) y = d;
  wire [7:0] w2 = mem[a] * 3;
  always @(w2) z = d + w2;
endmodule
