module c30_byte_en(input clk, input [31:0] d, input [3:0] be, input [3:0] ad, output reg [31:0] q); reg [31:0] m [0:15]; always @(posedge clk) begin if (be[0]) m[ad][7:0] <= d[7:0]; if (be[1]) m[ad][15:8] <= d[15:8]; if (be[2]) m[ad][23:16] <= d[23:16]; if (be[3]) m[ad][31:24] <= d[31:24]; q <= m[ad]; end
endmodule
