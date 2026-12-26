// about: a memory that nobody writes, 65,536 x 40 bits
// memory: mem 40 65536 image
module read_only(input clk, input [15:0] a0, input [15:0] a1, output [39:0] q0, output reg [39:0] q1);
  reg [39:0] mem [0:65535]; reg [15:0] pc = 16'd65535;
  initial $readmemh("mem.hex", mem);
  always @(posedge clk) begin pc <= a0; q1 <= mem[a1]; end
  assign q0 = mem[pc];
endmodule
