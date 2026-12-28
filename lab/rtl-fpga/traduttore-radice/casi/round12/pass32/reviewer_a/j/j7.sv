// j7 end of a burst
module t(input clk, input [31:0] adr, input [7:0] len, input [31:0] last, output reg hit); wire [31:0] e = adr + {22'd0, len, 2'b00}; always_ff @(posedge clk) hit <= e == last; endmodule
