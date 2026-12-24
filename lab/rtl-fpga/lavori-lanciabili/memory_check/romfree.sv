module romfree(input clk, input [9:0] a, output reg [31:0] q);
  reg [31:0] mem [0:1023] /*verilator public_flat_rw*/;
  always @(posedge clk) q <= mem[a];
endmodule
