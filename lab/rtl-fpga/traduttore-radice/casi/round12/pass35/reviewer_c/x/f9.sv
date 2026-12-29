module t(input clk, input [31:0] d, input [31:0] s, output logic [7:0] y); integer c; always @(posedge clk) begin if (c == 3) c <= 0; else c <= c + 1; y <= d[c*8 +: 8]; end endmodule
