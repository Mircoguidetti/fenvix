//--- y1
module t(input clk, input [7:0] d, output logic [9:0] y); function [1:0] f1(input [1:0] a); if (a[0]) f1 = a; endfunction
 function [1:0] f2(input [1:0] a); if (a[1]) f2 = a; endfunction
 function [1:0] f3(input [1:0] a); if (a[0]) f3 = ~a; endfunction
 function [1:0] f4(input [1:0] a); if (a[1]) f4 = ~a; endfunction
 function [1:0] f5(input [1:0] a); if (^a) f5 = a; endfunction
 assign y = {f1(d[1:0]), f2(d[3:2]), f3(d[5:4]), f4(d[7:6]), f5(d[1:0])}; endmodule
//--- y2
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], n [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 40; i++) begin n = m; c = c + n[0]; m <= '{d + i, b}; end y <= c; end endmodule
//--- y3
module t(input clk, input [7:0] d, b, input [6:0] k, output logic [7:0] y); logic [7:0] m [2], n [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < k; i++) begin n = m; c = c + n[0]; m <= '{d + i, b}; end y <= c; end endmodule
//--- y4
module t(input clk, input [7:0] d, b, input [3:0] k, output logic [7:0] y); logic [7:0] m [2], n [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 8; i++) begin if (i == k) break; n = m; c = c + n[0]; m <= '{d + i, b}; end y <= c; end endmodule
