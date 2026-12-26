module f4a (input clk, input [4:0] a, b, output reg [7:0] f); reg [4:0] y; task rev; input [4:0] g; output [4:0] t; integer i; for (i = 0; i < 5; i = i + 1) t[i] = g[4-i]; endtask
always @(posedge clk) begin rev(b, y); f <= a + y; end endmodule
module f4b (input clk, input [4:0] a, b, output reg [7:0] f); task rev; input [4:0] g; output [7:0] h; reg [4:0] t; integer i; begin for (i = 0; i < 5; i = i + 1) t[i] = g[4-i]; h = t + a; end endtask
reg [7:0] y; always @(posedge clk) begin rev(b, y); f <= y; end endmodule
module f4c (input clk, input [4:0] a, b, output reg [7:0] f); function [7:0] rev; input [4:0] g; reg [4:0] t; integer i; begin for (i = 0; i < 5; i = i + 1) t[i] = g[4-i]; rev = t + a; end endfunction
always @(posedge clk) f <= rev(b); endmodule
module f4d (input clk, input [4:0] a, b, output reg f); function signed [4:0] rev; input [4:0] g; integer i; for (i = 0; i < 5; i = i + 1) rev[i] = g[4-i]; endfunction
always @(posedge clk) f <= rev(b) < $signed(a); endmodule
module f4e (input clk, input [2:0] a, input [6:0] b, output reg [7:0] f); function [2:0] pri; input [6:0] g; integer i; begin pri[0] = g[1]; pri[1] = |g[3:2]; pri[2] = |g[6:4]; end endfunction
always @(posedge clk) case (pri(b)) 3'd0: f <= 8'h01; 3'd1: f <= 8'h02; 3'd2: f <= 8'h04; 3'd3: f <= 8'h08; 3'd4: f <= 8'h10; default: f <= a; endcase endmodule
module f4f (input clk, input [2:0] a, input [6:0] b, output reg [7:0] f); function pri; input [6:0] g; begin pri = ^g; end endfunction function [2:0] st; input [6:0] g; begin st = 0; st[0] = pri(g); st[2] = g[0]; end endfunction
always @(posedge clk) f <= 8'd1 << st(b); endmodule
