//C clk=2
module f_bigmem(input clk, input we, input [15:0] wa, input [15:0] ra, input [31:0] d, output reg [31:0] q); reg [31:0] m [0:65535]; always @(posedge clk) begin if (we) m[wa[3:0] * 4099] <= d; q <= m[ra[3:0] * 4099]; end endmodule
