module wb_guarded(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; always @(posedge clk) begin y <= w; if (s[0]) x = x + s; end endmodule
