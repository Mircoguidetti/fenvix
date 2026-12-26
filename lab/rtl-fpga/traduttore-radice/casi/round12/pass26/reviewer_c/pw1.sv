module pw1(input clk, input [69:0] w, input signed [69:0] ws, input [39:0] q, input signed [39:0] qs, input [12:0] i, input signed [12:0] is, input [6:0] n, input signed [3:0] m, input b, output [99:0] y0, output [99:0] y1, output [99:0] y2, output [99:0] y3, output [99:0] y4, output [99:0] y5, output [99:0] y6, output [99:0] y7, output [99:0] y8, output [99:0] y9, output [99:0] y10, output [99:0] y11, output [99:0] y12);
assign y0 = w ** n;
assign y1 = q ** n[2:0];
assign y2 = 70'd2 ** n;
assign y3 = 40'd2 ** n;
assign y4 = i ** 0;
assign y5 = w ** 2;
assign y6 = w ** w;
assign y7 = q ** q;
assign y8 = i ** q;
assign y9 = w ** b;
assign y10 = b ** w;
assign y11 = w ** {w, q};
assign y12 = (w | 1) ** 100;
endmodule
