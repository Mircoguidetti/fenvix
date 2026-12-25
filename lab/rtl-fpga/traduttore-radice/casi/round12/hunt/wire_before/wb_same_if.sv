module wb_same_if(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; always @(posedge clk) if (s[1]) begin y <= w; x = x + s; end endmodule
