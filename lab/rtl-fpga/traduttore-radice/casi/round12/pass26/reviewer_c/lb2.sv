module lb2(input clk, input [69:0] w, input signed [69:0] ws, input [39:0] q, input signed [39:0] qs, input [12:0] i, input signed [12:0] is, input [6:0] n, input signed [3:0] m, input b, output [99:0] y0, output [99:0] y1, output [99:0] y2, output [99:0] y3, output [99:0] y4, output [99:0] y5, output [99:0] y6, output [99:0] y7, output [99:0] y8, output [99:0] y9, output [99:0] y10, output [99:0] y11, output [99:0] y12, output [99:0] y13, output [99:0] y14, output [99:0] y15, output [99:0] y16);
assign y0 = w / q;
assign y1 = ws / qs;
assign y2 = ws / m;
assign y3 = ws % m;
assign y4 = ws % 70'sd9;
assign y5 = w % 70'd9;
assign y6 = q / n;
assign y7 = qs / m;
assign y8 = qs % m;
assign y9 = is / m;
assign y10 = is % m;
assign y11 = w / {q, i};
assign y12 = ws / -70'sd3;
assign y13 = qs / -40'sd8;
assign y14 = is % -13'sd4;
assign y15 = qs >>> 3;
assign y16 = ws / 70'sd8;
endmodule
