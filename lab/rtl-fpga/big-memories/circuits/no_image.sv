// about: 262,144 x 16 bits without an image: it starts from 0
// memory: mem 16 262144
module no_image(input clk, input we, input [17:0] a0, input [17:0] a1, input [15:0] d, output [15:0] q0, output reg [15:0] q1);
  reg [15:0] mem [0:262143]; reg [17:0] pc = 0;
  always @(posedge clk) begin pc <= a0; q1 <= mem[a1]; if (we) mem[a1] <= d; end
  assign q0 = mem[pc];
endmodule
