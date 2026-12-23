module q(input clk, input [1:0] s, input [5:0] v, input [2:0] i, input signed [3:0] sa, input signed [3:0] sb,
 output reg y0, y1, y2, y3, output [3:0] y4, y5, output y6, output reg [5:0] y7, output [3:0] y8, output reg [2:0] y9, output y10);
 always @(*) case (s) 2'b1x: y0 = 1; default: y0 = 0; endcase
 always @(*) if (s[0] === 1'bx) y1 = 1; else y1 = 0;
 always @(*) if (^s === 1'bx) y2 = 1; else y2 = 0;
 always @(*) casex (s) 2'b1x: y3 = 1; default: y3 = 0; endcase
 assign y4 = v[i +: 4];
 assign y5 = v[i -: 4];
 assign y6 = v[i];
 always @(posedge clk) y7 <= v;
 assign y8 = sa / 4'sd3;
 always @(*) casez (s) 2'b?1: y9 = 1; 2'b1?: y9 = 2; default: y9 = 3; endcase
 assign y10 = (s == 2'b1x);
endmodule
