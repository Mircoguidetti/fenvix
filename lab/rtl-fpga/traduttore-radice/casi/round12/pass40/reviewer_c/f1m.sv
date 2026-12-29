// scratchpad of 128 bytes: the middle byte of a word goes in
module f1m (input logic clk, we, input logic [23:0] d, input logic [6:0] a, output logic [7:0] q);
  logic [7:0] mem [128];
  always_ff @(posedge clk) begin if (we) mem[a] <= d[15:8]; q <= mem[a]; end
endmodule
