// about: 16,384 x 64 bits: only slices, one bank
// memory: mem 64 16384 image
module width_only(input clk, input we, input [13:0] a0, input [14:0] a1, input [63:0] d, output [63:0] q0, output reg [63:0] q1);
  reg [63:0] mem [0:16383]; reg [13:0] pc = 14'd16383;
  initial $readmemh("mem.hex", mem);
  always @(posedge clk) begin pc <= a0; q1 <= mem[a1]; if (we) mem[a1] <= d; end
  assign q0 = mem[pc];
endmodule
