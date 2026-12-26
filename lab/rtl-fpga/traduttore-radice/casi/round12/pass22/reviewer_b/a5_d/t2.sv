module t(input clk, input [7:0] a, input en, output logic [7:0] y,y1,y2,y3);
reg enl; always @(clk or en) if (!clk) enl=en; wire g=clk&enl; always @(posedge g) y<=a;
wire ng=~clk; always @(posedge ng) y1<=y; reg [1:0] c; always @(posedge clk) c<=c+1; wire q=c[1]; always @(posedge q or negedge clk) if (q) y2<=y2+1; else y2<=y1; always @(clk) y3 = clk ? a : y;
endmodule
