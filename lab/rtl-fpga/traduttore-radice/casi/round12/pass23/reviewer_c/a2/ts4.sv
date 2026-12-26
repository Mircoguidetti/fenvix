package q4; function automatic [7:0] f(input [7:0] x); return x+1; endfunction endpackage package r4; function automatic [7:0] f(input [7:0] x); return x+2; endfunction endpackage
module ts4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q4::*; import r4::f; assign y=f(a[7:0]); wire [7:0] z=a+2; assign e=z; endmodule 
