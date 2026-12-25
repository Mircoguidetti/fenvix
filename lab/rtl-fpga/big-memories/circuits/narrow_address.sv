// about: one port has an address of 14 bits, that never reaches the second bank, and one of 16
// memory: mem 17 65536 image
module narrow_address(input clk, input we, input we1, input [13:0] a0, input [15:0] a1, input [16:0] d, output [16:0] q0, output [16:0] q1);
  reg [16:0] mem [0:65535]; reg [13:0] p0 = 0; reg [15:0] p1 = 16'd32768;
  initial $readmemh("mem.hex", mem);
  always @(posedge clk) begin p0 <= a0; p1 <= a1; if (we) mem[a0] <= d; if (we1) mem[a1] <= ~d; end
  assign q0 = mem[p0]; assign q1 = mem[p1];
endmodule
