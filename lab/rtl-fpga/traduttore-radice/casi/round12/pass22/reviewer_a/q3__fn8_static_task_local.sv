// fn8 static task local
module t(input clk, input [7:0] a, output logic [7:0] g, h); task k(input [7:0] x, output [7:0] y); reg [7:0] c; begin if (x[0]) c = x; y = c; end endtask always_ff @(posedge clk) k(a, g); logic [7:0] c = 0; always_ff @(posedge clk) if (a[0]) begin c = a; h <= a; end else h <= c; endmodule
