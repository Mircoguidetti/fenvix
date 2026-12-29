module t(input clk, input a, b, input [7:0] d, output logic [7:0] y); wire q = a / b, r = a % b; always_ff @(posedge clk) if (q) y <= d; else if (r) y <= ~d; endmodule
