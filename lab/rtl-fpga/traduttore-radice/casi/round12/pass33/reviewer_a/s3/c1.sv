module t(input clk, input signed a, b, input [7:0] d, output logic [7:0] y); wire signed q = a / b; always_ff @(posedge clk) if (!q && d == 8'h5a) y <= d; endmodule
