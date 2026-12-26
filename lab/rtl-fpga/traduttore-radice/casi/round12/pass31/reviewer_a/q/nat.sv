// an irq block of a bus: the mask of this configuration leaves nothing pending
module irq(input clk, input [7:0] src, en, input [7:0] stat, output logic [7:0] seen);
  wire [7:0] masked = src & en; wire [7:0] pend = masked & ~src;
  always @(pend) seen = stat;
endmodule
module t(input clk, input [7:0] src, en, output [7:0] seen);
  logic [7:0] stat = 8'h11; always_ff @(posedge clk) stat <= stat + 8'd1; irq u(clk, src, en, stat, seen);
endmodule
