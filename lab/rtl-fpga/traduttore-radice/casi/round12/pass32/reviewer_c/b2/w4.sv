module t(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] w = 8'd5; always @(w) o = a + w; endmodule
