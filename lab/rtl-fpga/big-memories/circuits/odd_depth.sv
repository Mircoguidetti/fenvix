// about: a depth that is not a power of 2, and addresses past the end, read and written
// memory: mem 16 100003 image
module odd_depth(input clk, input we, input [16:0] a0, input [18:0] a1, input [16:0] a2, input [15:0] d, output [15:0] q0, output [15:0] q1);
  reg [15:0] mem [0:100002]; reg [16:0] pc = 17'd100003;
  initial $readmemh("mem.hex", mem);
  always @(posedge clk) begin pc <= a0; if (we) mem[a2] <= d; if (!we) mem[a1] <= ~d; end
  assign q0 = mem[pc]; assign q1 = mem[a1];
endmodule
