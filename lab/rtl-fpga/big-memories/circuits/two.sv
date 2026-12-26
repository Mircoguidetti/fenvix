// about: the word of a big memory is the address of another big one, next to a small one
// memory: first 17 65536 image
// memory: second 16 131072
// memory: little 16 256
module two(input clk, input we, input [15:0] a0, input [16:0] a1, input [7:0] a2, input [15:0] d, output [16:0] q0, output [15:0] q1, output reg [15:0] q2);
  reg [16:0] first [0:65535]; reg [15:0] second [0:131071]; reg [15:0] little [0:255]; reg [15:0] pc = 16'd1;
  initial $readmemh("first.hex", first);
  always @(posedge clk) begin
    pc <= a0; q2 <= little[a2];
    if (we) begin second[a1] <= d; little[a2] <= second[first[a0]]; end
    if (d[0]) second[first[pc]] <= ~d;
    if (d[1]) first[a0] <= a1;
  end
  assign q0 = first[pc]; assign q1 = second[first[pc]];
endmodule
