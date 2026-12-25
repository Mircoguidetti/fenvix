// about: every output is a register, as the shell for UVM wants (g1-g2)
// image: mem loadable
// second: four.hex four_b.hex
// early: 1
module shell(input clk, input we, input [1:0] a, input [7:0] d, output reg [7:0] q, output reg [15:0] sum);
  reg [7:0] mem [0:3]; reg [1:0] pc = 0;
  initial begin q = 0; sum = 0; end
  initial $readmemh("four.hex", mem);
  always @(posedge clk) begin pc <= pc + 1; q <= mem[pc]; sum <= sum + {8'd0, mem[pc] ^ d}; if (we) mem[a] <= d; end
endmodule
