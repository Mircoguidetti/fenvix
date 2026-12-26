module f5a (input clk, input [99:0] d, input [6:0] a, output reg [15:0] f); always @(posedge clk) f <= par(d) + a;
function [6:0] par; input [99:0] g; integer i; for (i = 0; i < 100; i = i + 1) if (i < 7) par[i] = g[i]; else par[i % 7] = par[i % 7] ^ g[i]; endfunction endmodule
module f5b (input clk, input [99:0] d, input [6:0] a, output reg [15:0] f); always @(posedge clk) f <= par(d) + a;
function [6:0] par; input [99:0] g; integer i; begin for (i = 0; i < 7; i = i + 1) par[i] = 0; for (i = 0; i < 100; i = i + 1) par[i % 7] = par[i % 7] ^ g[i]; end endfunction endmodule
module f5c (input clk, input [79:0] d, input [6:0] a, output reg [15:0] f); always @(posedge clk) f <= cnt(d) + a;
function [39:0] cnt; input [79:0] g; integer i; for (i = 0; i < 80; i = i + 1) if (i[0]) cnt[i >> 1] = g[i] ^ g[i-1]; endfunction endmodule
module f5d (input clk, input [255:0] d, input [6:0] a, output reg [15:0] f); always @(posedge clk) f <= cnt(d) + a;
function [4:0] cnt; input [255:0] g; integer i; for (i = 0; i < 256; i = i + 1) cnt[i % 5] = g[i]; endfunction endmodule
