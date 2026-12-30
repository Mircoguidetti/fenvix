module cell_(input s, input [7:0] a, output logic [7:0] y);
 always @(s) y = s ? a : ~a;
endmodule
module w2(input x, input [7:0] a, output [7:0] y0, y1);
 cell_ u0(.s(1'b0), .a(a), .y(y0)); cell_ u1(.s(x), .a(a), .y(y1));
endmodule
