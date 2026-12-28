module t(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] w = a & ~a; always @(w) o = o + 8'd3; endmodule
