module t(input clk, input [7:0] d, output logic [7:0] q); initial q <= 5; always_ff @(posedge clk) begin int i; i=0; while (i<8) begin if (d[i]) q[i] <= d[7-i]; i++; end end endmodule
