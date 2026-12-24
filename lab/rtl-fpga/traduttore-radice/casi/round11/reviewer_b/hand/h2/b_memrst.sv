//C clk=2
module b_memrst(input clk, input rst_n, input we, input [3:0] wa, input [3:0] ra, input [7:0] d, output reg [7:0] q); reg [7:0] m [0:15]; integer i; always @(posedge clk or negedge rst_n) if (!rst_n) begin for (i = 0; i < 16; i = i + 1) m[i] <= i * 3; q <= 0; end else begin if (we) m[wa] <= d; q <= m[ra]; end endmodule
