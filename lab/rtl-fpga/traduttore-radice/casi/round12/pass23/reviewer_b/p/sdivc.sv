module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={16'(sa/4),16'(sa%8),16'(sa/-4),16'(sa*-1)}; function automatic logic [15:0] q(int x,int d,logic m); int ax; ax=x<0?-x:x; q=m?ax%d:ax/d; if (x<0) q=-q; endfunction assign r={q(sa,4,0),q(sa,8,1),16'(-q(sa,4,0)),16'(-sa)};

endmodule
