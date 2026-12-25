// about: the first address is out of the memory; the file is short
// image: mem loadable
// second: four.hex four_b.hex
// early: 1
// outside: 1
module outside(input clk, input we, input [7:0] d, output [7:0] q);
  reg [7:0] mem [0:4]; reg [2:0] pc = 3'd6;
  initial $readmemh("four.hex", mem);
  always @(posedge clk) begin pc <= pc + 3'd1; if (we && pc < 5) mem[pc] <= d; end
  assign q = pc < 5 ? mem[pc] : 8'h77;
endmodule
