//--- x1
module t(input clk, input [7:0] d, output logic [7:0] y); function [1:0] f1(input [1:0] a); f1[0] = a[0]; endfunction
 function [1:0] f2(input [1:0] a); f2[0] = a[1]; endfunction
 function [1:0] f3(input [1:0] a); f3[1] = a[0]; endfunction
 function [1:0] f4(input [1:0] a); f4[1] = a[1]; endfunction
 function [1:0] f5(input [1:0] a); if (a[0]) f5 = a; endfunction
 assign y = {f1(d[1:0]), f2(d[3:2]), f3(d[5:4]), f4(d[7:6])} ^ f5(d[1:0]); endmodule
//--- x2
module t(input clk, input [7:0] d, output logic y); localparam logic [7:0] L [2] = '{8'd3, 8'd200}; always_comb begin y = 0; for (int i = 0; i < 4; i++) if (8'(d + i) inside {L}) y = 1; end endmodule
//--- x3
module t(input clk, input [31:0] d, output logic y); localparam logic [7:0] L [2] = '{8'd3, 8'd200}; assign y = 8'(d) inside {L}; endmodule
//--- x4
module t(input clk, input [31:0] d, output logic y); localparam logic [7:0] L [2] = '{8'd3, 8'd200}; assign y = d[7:0] inside {L}; endmodule
