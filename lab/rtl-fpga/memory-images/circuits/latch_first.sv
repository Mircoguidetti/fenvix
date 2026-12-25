// about: a latch that is open at time 0 starts from a word of the memory: with another file it would start from another value
// image: mem fixed
// second: four.hex four_b.hex
module latch_first(input clk, input we, input hold, input [1:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] held);
  reg [7:0] mem [0:3]; reg [1:0] pc = 0; reg closed = 0;
  initial $readmemh("four.hex", mem);
  always @* if (!closed) held = mem[pc];
  always @(posedge clk) begin pc <= pc + 1; closed <= hold; if (we) mem[a] <= d; q <= held; end
endmodule
