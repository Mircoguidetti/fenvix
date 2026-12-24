module rom(input clk, input [2:0] a, output reg [7:0] q);
  reg [7:0] mem [0:7];
  initial $readmemh("img.hex", mem);
  always @(posedge clk) q <= mem[a];
endmodule
