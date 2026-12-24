//C clk=2
module e_rflatch(input clk, input [3:0] we, input [7:0] wd, input [1:0] ra, output [7:0] rd);
  reg [7:0] wq; always @(posedge clk) wq <= wd;
  reg [7:0] mem [0:3];
  genvar i; generate for (i = 0; i < 4; i = i + 1) begin : w always_latch if (we[i] & ~clk) mem[i] = wq; end endgenerate
  assign rd = mem[ra];
endmodule
