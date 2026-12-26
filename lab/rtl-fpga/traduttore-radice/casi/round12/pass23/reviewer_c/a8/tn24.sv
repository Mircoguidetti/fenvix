
module tn24(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; function automatic logic signed [15:0] f(input logic signed [15:0] q); return q; endfunction assign y=f(s[7:0]); assign e=64'(a[7:0]); endmodule 
