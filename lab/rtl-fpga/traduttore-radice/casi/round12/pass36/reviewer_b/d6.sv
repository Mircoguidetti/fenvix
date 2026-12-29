// parity-checked configuration of an AI tile: the word is written only if its CRC is right
module d6(input clk, input rst, input we, input [1:0] wa, input [47:0] d, input [15:0] crc, input [1:0] ra, output [47:0] y, output reg [47:0] last);
reg [47:0] w [0:3];
function automatic [15:0] f(input [47:0] x); integer i; begin f = 16'hffff; for (i=47;i>=0;i=i-1) f = {f[14:0],1'b0} ^ ((f[15]^x[i]) ? 16'h1021 : 16'h0); end endfunction
always @(posedge clk) begin if (rst) last <= 0; else last <= d; if (we && crc == f(d)) w[wa] <= d; end
assign y = w[ra];
endmodule
