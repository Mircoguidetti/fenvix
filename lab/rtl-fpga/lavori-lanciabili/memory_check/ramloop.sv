module ramloop(input clk, input we, input [9:0] a, input [31:0] d, output reg [31:0] q);
  reg [31:0] mem [0:1023]; integer i;
  initial for (i = 0; i < 1024; i = i + 1) mem[i] = i + 1;
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
