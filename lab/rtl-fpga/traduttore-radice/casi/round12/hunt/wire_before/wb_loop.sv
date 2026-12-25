module wb_loop(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; always @(posedge clk) begin y <= w; for (int i = 0; i < 3; i++) x = x + s[i]; end endmodule
