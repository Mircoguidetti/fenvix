// about: 131,072 x 76 bits with an image: the proof that closes the work. 4 banks of 5 slices, 20 pieces, all of them full
// memory: mem 76 131072 image
module opening(input clk, input we0, input we1, input [16:0] a0, input [16:0] a1, input [16:0] a2, input [75:0] d0, input [75:0] d1,
               output [75:0] q0, output reg [75:0] q1, output [75:0] q2);
  reg [75:0] mem [0:131071]; reg [16:0] pc = 17'd32767;
  initial $readmemh("mem.hex", mem);
  always @(posedge clk) begin
    pc <= a0; q1 <= mem[a1];
    if (we0) mem[a2] <= d0;
    if (we1) mem[a1] <= d1;
  end
  assign q0 = mem[pc];
  assign q2 = mem[a2];
endmodule
