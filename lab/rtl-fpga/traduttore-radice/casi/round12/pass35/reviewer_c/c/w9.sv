module t(input clk, input wa, wb, input [9:0] a, input [9:0] b, input [7:0] d, e, output logic [7:0] q); logic [7:0] m[0:1023]; always @(posedge clk) begin if (wa) m[a] = d; q = m[b]; end endmodule
