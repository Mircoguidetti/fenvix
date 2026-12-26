// the same in the forms of old Verilog; the function is never `automatic`
module f2a (input [4:0] a, b, output [7:0] f); assign f = a + rev(b);
function [4:0] rev; input [4:0] g; integer i; for (i = 0; i < 5; i = i + 1) rev[i] = g[4-i]; endfunction endmodule
module f2b (input [4:0] a, b, output f); assign f = rev(b) == a;
function [4:0] rev; input [4:0] g; begin rev[4] = g[0]; rev[3] = g[1]; rev[2:0] = {g[2], g[3], g[4]}; end endfunction endmodule
module f2c (input clk, input [5:0] a, b, output reg [15:0] f); always @(posedge clk) case (enc(b)) 0: f <= a; 1: f <= ~a; 5: f <= 7; default: f <= {a, 3'd1}; endcase
function [2:0] enc; input [5:0] g; begin enc[0] = ^g[2:0]; enc[2:1] = g[5:4]; end endfunction endmodule
module f2d (input clk, input [6:0] d, input [6:0] c, output reg ok); always @(posedge clk) ok <= crc(d) == c;
function [6:0] crc; input [6:0] g; integer i; begin for (i = 0; i < 7; i = i + 1) crc[i] = g[i] ^ g[(i + 3) % 7]; end endfunction endmodule
module f2e (input clk, input [11:0] d, input [2:0] s, output reg [19:0] y, output reg [3:0] z); reg [15:0] m [0:15]; always @(posedge clk) begin m[sel(d)] <= d; y <= m[d[3:0]]; z <= m[sel(~d)]; end
function [3:0] sel; input [11:0] g; integer i; begin for (i = 0; i < 4; i = i + 1) sel[i] = g[3*i] ^ g[3*i+1]; end endfunction endmodule
module f2f (input [39:0] a, b, output [63:0] f); assign f = a + rev(b);
function [39:0] rev; input [39:0] g; integer i; for (i = 0; i < 40; i = i + 1) rev[i] = g[39-i]; endfunction endmodule
module f2g (input [69:0] a, b, output [79:0] f); assign f = a + rev(b);
function [69:0] rev; input [69:0] g; integer i; for (i = 0; i < 70; i = i + 1) rev[i] = g[69-i]; endfunction endmodule
module f2h (input [4:0] a, b, output [7:0] f); assign f = a + rev(b);
function [4:0] rev; input [4:0] g; integer i; /* verilator no_inline_task */ for (i = 0; i < 5; i = i + 1) rev[i] = g[4-i]; endfunction endmodule
module f2i (input [4:0] a, b, input [2:0] n, output [7:0] f); assign f = a + rev(b, n);
function [4:0] rev; input [4:0] g; input [2:0] n; integer i; begin rev[4:2] = n; rev[1:0] = 0; for (i = 0; i < n; i = i + 1) rev[i % 5] = g[4 - i % 5]; end endfunction endmodule
