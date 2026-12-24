//C clk=2
module e_rflatch_c(input clk, input we, input [7:0] wd, output [7:0] rd);
  reg [7:0] wq; always @(posedge clk) wq <= wd; reg [7:0] mem [0:1]; always_latch if (we & ~clk) mem[1] = wq; assign rd = mem[1];
endmodule
