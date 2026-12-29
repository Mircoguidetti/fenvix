// scratchpad of 128 bytes: the middle byte of a word goes in
module f1s (input logic clk, we, input logic [23:0] d, input logic [6:0] a, output logic [7:0] q);
  logic [7:0] mem [64];
  always_ff @(posedge clk) begin if (we) mem[a[5:0]] <= d[15:8]; q <= mem[a[5:0]]; end
endmodule
