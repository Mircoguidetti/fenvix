//C clk=2
module f_bigmeminit(input clk, input we, input [11:0] wa, input [11:0] ra, input [31:0] d, output reg [31:0] q); reg [31:0] m [0:4095]; integer i; initial for (i = 0; i < 4096; i = i + 1) m[i] = 0; always @(posedge clk) begin if (we) m[wa & 7] <= d; q <= m[ra & 7]; end endmodule
