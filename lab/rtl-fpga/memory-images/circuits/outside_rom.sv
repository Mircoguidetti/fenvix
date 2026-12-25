// about: memory_check/romfree.sv: never written, no contents, filled from outside by name
// loadable: mem
// image: mem loadable
// second: - word_k.hex
module outside_rom(input clk, input [9:0] a, output reg [31:0] q);
  reg [31:0] mem [0:1023] /*verilator public_flat_rw*/;
  always @(posedge clk) q <= mem[a];
endmodule
