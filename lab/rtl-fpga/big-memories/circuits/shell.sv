// about: 100,000 x 20 bits with an image, all the outputs in registers: the circuit of the UVM shell, which takes no other outputs
// memory: mem 20 100000 image
module shell(input clk, input we, input [16:0] a0, input [16:0] a1, input [19:0] d0, output reg [19:0] q0, output reg [19:0] q1, output reg [16:0] pc);
  reg [19:0] mem [0:99999];
  initial begin $readmemh("mem.hex", mem); pc = 17'd65535; end
  always @(posedge clk) begin
    pc <= a0; q0 <= mem[pc]; q1 <= mem[a1];
    if (we) mem[a1] <= d0;
  end
endmodule
