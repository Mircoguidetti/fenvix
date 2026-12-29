module t(input clk, input [3:0] a, output logic [3:0] y); wire [3:0] w; alias w = a; always_ff @(posedge clk) y <= w; endmodule
