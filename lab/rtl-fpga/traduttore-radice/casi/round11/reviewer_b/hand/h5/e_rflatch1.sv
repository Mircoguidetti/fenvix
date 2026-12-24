//C clk=2
module e_rflatch1(input clk, input we, input [7:0] wd, output [7:0] rd);
  reg [7:0] mem [0:1]; always_latch if (we & ~clk) mem[0] = wd; always_latch if (we & clk) mem[1] = wd; assign rd = mem[0] ^ mem[1];
endmodule
