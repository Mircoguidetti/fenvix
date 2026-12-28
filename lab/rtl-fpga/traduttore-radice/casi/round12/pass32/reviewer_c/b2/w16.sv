module t(input clk, input [7:0] a, output logic [7:0] o); wire [31:0] w = {24'd0, a} & 32'hffffff00; always @(w) o = a + 1; endmodule
