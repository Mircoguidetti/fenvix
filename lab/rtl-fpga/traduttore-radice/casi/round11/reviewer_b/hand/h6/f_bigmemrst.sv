//C clk=2
module f_bigmemrst(input clk, input rst, input we, input [11:0] wa, input [11:0] ra, input [31:0] d, output reg [31:0] q); reg [31:0] m [0:4095]; integer i; always @(posedge clk) if (rst) for (i = 0; i < 4096; i = i + 1) m[i] <= 0; else begin if (we) m[wa & 7] <= d; q <= m[ra & 7]; end endmodule
