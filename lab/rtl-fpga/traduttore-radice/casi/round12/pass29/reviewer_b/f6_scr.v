// scrambler and crc with old functions, 7 and 5 bits
module scr (input clk, input rst, input [7:0] d, input en, output reg [7:0] q, output reg [4:0] c5, output reg ok, output [6:0] st, output reg [15:0] c16); reg [6:0] l; assign st = l;
function [14:0] step; input [6:0] s; input [7:0] x; integer i; reg [6:0] t; reg [7:0] o; begin t = s; for (i = 0; i < 8; i = i + 1) begin o[i] = x[i] ^ t[6]; t = {t[5:0], t[6] ^ t[3]}; end step = {t, o}; end endfunction
function [4:0] crc5; input [4:0] c; input [7:0] x; integer i; reg f; begin crc5 = c; for (i = 0; i < 8; i = i + 1) begin f = crc5[4] ^ x[i]; crc5 = {crc5[3:0], 1'b0} ^ (f ? 5'h05 : 5'h00); end end endfunction
function [4:0] rev5; input [4:0] x; integer i; for (i = 0; i < 5; i = i + 1) rev5[i] = x[4 - i]; endfunction
function [15:0] crc16; input [15:0] c; input [7:0] x; begin crc16[0] = c[8] ^ c[12] ^ x[0] ^ x[4]; crc16[1] = c[9] ^ c[13] ^ x[1] ^ x[5]; crc16[15:2] = {c[7:0], c[15:10]} ^ {x[5:0], x}; end endfunction
always @(posedge clk) if (rst) begin l <= 7'h7f; c5 <= 5'h1f; ok <= 0; c16 <= 16'hffff; end else if (en) begin {l, q} <= step(l, d); c5 <= crc5(c5, d); ok <= rev5(~crc5(c5, d)) == d[4:0]; c16 <= crc16(c16, d); end endmodule
