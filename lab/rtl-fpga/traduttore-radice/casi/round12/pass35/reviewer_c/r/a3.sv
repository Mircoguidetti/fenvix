module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] s; always @(posedge clk) begin s = s + a; end always @(posedge clk) begin y <= s; end endmodule
