module s2(input clk, input [3:0] a = 4'h9, output [3:0] y, output logic [3:0] r); assign y = a + 1; initial r = y; always_ff @(posedge clk) r <= r + a; endmodule
module p2(input clk, input [3:0] x, output [3:0] y0,y1,r0,r1,y2,r2); s2 a(.clk,.y(y0),.r(r0)); s2 b(.clk,.a(y0),.y(y1),.r(r1)); wire [3:0] c = 4'h2; s2 d(.clk,.a(c),.y(y2),.r(r2)); endmodule
