// about: more than 65,536 bits with contents from a loop, without files
// image: mem fixed
module loop_only(input clk, input we, input [11:0] a, input [31:0] d, output reg [31:0] q);
  reg [31:0] mem [0:4095]; integer i;
  initial for (i = 0; i < 4096; i = i + 1) mem[i] = i * 32'd2654435761 + 1;
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
