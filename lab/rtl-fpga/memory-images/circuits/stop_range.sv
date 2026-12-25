// about: a file longer than the range that it is read into: Verilator stops too
// stop: word.hex
module stop_range(input clk, input [3:0] we, input [5:0] a, input [31:0] d, output [31:0] q, output reg [31:0] p);
  reg [31:0] mem [0:63]; reg [5:0] pc = 0; integer i;
  initial $readmemh("word.hex", mem, 0, 63);
  always @(posedge clk) begin for (i = 0; i < 4; i = i + 1) if (we[i]) mem[a][8*i +: 8] <= d[8*i +: 8]; pc <= pc + 1; p <= mem[pc]; end
  assign q = mem[a];
endmodule
