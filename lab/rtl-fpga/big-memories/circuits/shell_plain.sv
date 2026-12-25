// about: 40,000 x 16 bits without an image, all the outputs in registers: the UVM shell of a circuit that has no images at all
// memory: mem 16 40000
module shell_plain(input clk, input we, input [15:0] a0, input [15:0] a1, input [15:0] d0, output reg [15:0] q0, output reg [15:0] q1, output reg [15:0] pc);
  reg [15:0] mem [0:39999];
  always @(posedge clk) begin
    pc <= a0; q0 <= mem[pc]; q1 <= mem[a1];
    if (we) mem[a1] <= d0;
  end
endmodule
