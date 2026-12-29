module t(input clk, output logic [3:0] y); logic [3:0] a, b; initial a = 3; initial b = a + 1; initial y = b + 1; always_ff @(posedge clk) begin a <= b; b <= y; y <= a; end endmodule
