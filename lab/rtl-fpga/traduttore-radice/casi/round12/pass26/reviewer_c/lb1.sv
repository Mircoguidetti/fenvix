module lb1(input clk, input [69:0] w, input signed [69:0] ws, input [39:0] q, input signed [39:0] qs, input [12:0] i, input signed [12:0] is, input [6:0] n, input signed [3:0] m, input b, output [99:0] y0, output [99:0] y1, output [99:0] y2, output [99:0] y3, output [99:0] y4, output [99:0] y5, output [99:0] y6, output [99:0] y7, output [99:0] y8, output [99:0] y9, output [99:0] y10, output [99:0] y11, output [99:0] y12, output [99:0] y13, output [99:0] y14);
assign y0 = w ** n;
assign y1 = q ** n[2:0];
assign y2 = i ** m;
assign y3 = is ** m;
assign y4 = qs ** n[1:0];
assign y5 = is ** n;
assign y6 = 70'd2 ** n;
assign y7 = 40'd2 ** n;
assign y8 = 13'sd2 ** m;
assign y9 = (-13'sd1) ** m;
assign y10 = i ** 0;
assign y11 = w ** 2;
assign y12 = ws ** 3;
assign y13 = q ** q[1:0];
assign y14 = is ** 3;
endmodule
