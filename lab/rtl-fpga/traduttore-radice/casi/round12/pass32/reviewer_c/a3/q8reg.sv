module t(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] w = 8'd7; always @(w) o = w + 8'd3; endmodule
