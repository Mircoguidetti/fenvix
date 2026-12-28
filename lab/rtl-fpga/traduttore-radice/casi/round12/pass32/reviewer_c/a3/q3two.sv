module t(input clk, input [7:0] a, output logic [7:0] o, p); wire [7:0] w = a & ~a; always @(w) o = w + 8'd3; always @(w or posedge clk) p <= p + 1; endmodule
