// about: a small memory with contents and no file is made of registers, as before: no image
module small_loop(input clk, input we, input [1:0] a, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:3]; integer i;
  initial for (i = 0; i < 4; i = i + 1) mem[i] = i * 8'd17 + 1;
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
