// us6 task writes module var incomplete input arg static read
module t(input clk, input [7:0] a, output logic [7:0] g, h); task k(input [7:0] x); reg [7:0] c; begin c[3:0] = x[3:0]; if (x[4]) c[7:4] = x[7:4]; g <= c; end endtask always_ff @(posedge clk) k(a); logic [7:0] c; always_ff @(posedge clk) begin c[3:0] = a[3:0]; if (a[4]) c[7:4] = a[7:4]; h <= c; end endmodule
