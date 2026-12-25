module t(input clk, input [64:0] a, b, input c, input [7:0] d, output logic o, output logic [7:0] y); wire x = 1'((a + b) >> 64) ^ c; always @(posedge clk) begin if (x) y <= d; o <= !x; end endmodule
