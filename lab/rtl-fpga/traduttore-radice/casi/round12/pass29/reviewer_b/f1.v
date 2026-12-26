// gray to binary, as everybody writes it, inside of a comparison of 32 bits
module f1 (input clk, input [4:0] a, b, output reg f);
always @(posedge clk) f <= (a - g2b(b)) >= 14;
function [4:0] g2b; input [4:0] g; integer i; begin g2b[4] = g[4]; for (i = 3; i >= 0; i = i-1) g2b[i] = g2b[i+1] ^ g[i]; end endfunction
endmodule
module f1a (input clk, input [4:0] a, b, output reg f);
always @(posedge clk) f <= (a - g2b(b)) >= 14;
function automatic [4:0] g2b(input [4:0] g); g2b[4] = g[4]; for (int i = 3; i >= 0; i--) g2b[i] = g2b[i+1] ^ g[i]; endfunction
endmodule
module f1b (input [4:0] a, b, output [7:0] f);
assign f = a + g2b(b);
function automatic [4:0] g2b(input [4:0] g); g2b[4] = g[4]; for (int i = 3; i >= 0; i--) g2b[i] = g2b[i+1] ^ g[i]; endfunction
endmodule
module f1c (input [4:0] a, b, output [4:0] f, output g);
assign f = g2b(b); assign g = g2b(b) == a;
function automatic [4:0] g2b(input [4:0] g); g2b[4] = g[4]; for (int i = 3; i >= 0; i--) g2b[i] = g2b[i+1] ^ g[i]; endfunction
endmodule
module f1d (input [4:0] a, b, output [7:0] f);
assign f = a + rev(b);
function automatic [4:0] rev(input [4:0] g); logic [4:0] t; for (int i = 0; i < 5; i++) t[i] = g[4-i]; return t; endfunction
endmodule
module f1e (input [4:0] a, b, output logic [7:0] f); logic [4:0] y; task automatic rev(input [4:0] g, output [4:0] t); for (int i = 0; i < 5; i++) t[i] = g[4-i]; endtask
always_comb begin rev(b, y); f = 8'(a) + 8'(y); end
endmodule
module f1f (input clk, input [4:0] a, b, output reg [7:0] f); reg [4:0] y; integer i;
always @(posedge clk) begin for (i = 0; i < 5; i = i + 1) y[i] = b[4-i]; f <= a + y; end
endmodule
module f1g (input [4:0] a, b, output [7:0] f);
assign f = 8'(rev(b)) ^ 8'(a);
function automatic [4:0] rev(input [4:0] g); for (int i = 0; i < 5; i++) rev[i] = g[4-i]; endfunction
endmodule
module f1h (input [4:0] a, b, output f);
assign f = rev(b) == a;
function automatic [4:0] rev(input [4:0] g); /* verilator no_inline_task */ for (int i = 0; i < 5; i++) rev[i] = g[4-i]; endfunction
endmodule
module f1i (input [6:0] a, b, output f, output [7:0] h); typedef struct packed {logic [2:0] x; logic [3:0] y;} s;
function automatic s mk(input [6:0] g); mk.x = g[2:0]; mk.y = g[6:3]; endfunction s z; assign z = mk(b); assign f = mk(b) > a; assign h = mk(b);
endmodule
