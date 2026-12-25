// a memory of 10 words with an address of 4 bits: reads and writes after its end
module m(input clk, input we, input [3:0] at, input [7:0] d, output [7:0] now, output [7:0] other);
  reg [7:0] mem [0:9]; reg [3:0] last = 0;
  assign now = mem[at]; assign other = mem[last] + d;
  always @(posedge clk) begin last <= at; if (we) mem[at] <= d; end
endmodule
