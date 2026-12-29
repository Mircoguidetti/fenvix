module t(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] w; initial begin w = 0; y = 3; end assign w = a; always @(posedge clk) y <= w; endmodule
