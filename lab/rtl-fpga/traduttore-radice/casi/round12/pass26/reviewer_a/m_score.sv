module score(input clk, rst, input [4:0] s, c, input se, ce, output logic [31:0] b); always_ff @(posedge clk) if (rst) b <= 0; else begin if (ce) b[c] <= 0; if (se) b[s] <= 1; end endmodule
