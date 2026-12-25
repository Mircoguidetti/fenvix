module t(input clk, input [7:0] d, output logic [9:0] y); function [1:0] f1(input [1:0] a); if (a[0]) f1 = a; endfunction
 function [1:0] f2(input [1:0] a); if (a[1]) f2 = a; endfunction
 function [1:0] f3(input [1:0] a); if (a[0]) f3 = ~a; endfunction
 function [1:0] f4(input [1:0] a); if (a[1]) f4 = ~a; endfunction
 function [1:0] f5(input [1:0] a); if (^a) f5 = a; endfunction
 assign y = {f1(d[1:0]), f2(d[3:2]), f3(d[5:4]), f4(d[7:6]), f5(d[1:0])}; endmodule
