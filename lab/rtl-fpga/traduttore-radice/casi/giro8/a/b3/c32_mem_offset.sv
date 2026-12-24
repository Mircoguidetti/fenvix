module c32_mem_offset(input clk, input [7:0] d, input [3:0] wa, input [3:0] ra, input we, output reg [7:0] q); reg [7:0] m [3:12]; always @(posedge clk) begin if (we) m[wa] <= d; q <= m[ra]; end
endmodule
