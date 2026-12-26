// us1 static task out in while with known rounds
module t(input clk, input [7:0] a, output logic [7:0] g, h); task k(input [7:0] x, output [7:0] y); integer i; begin i = 0; while (i < 4) begin y[i] = x[i]; i = i + 1; end if (x[7]) y[7:4] = 0; end endtask always_ff @(posedge clk) k(a, g); always_ff @(posedge clk) begin h[3:0] <= a[3:0]; if (a[7]) h[7:4] <= 0; end endmodule
