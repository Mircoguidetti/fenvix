module c34_mem_blocking(input clk, input [7:0] d, input [2:0] wa, input [2:0] wb, input we, output reg [7:0] q); reg [7:0] m [0:7]; always @(posedge clk) begin if (we) m[wa] = d; q <= m[wb]; end
endmodule
