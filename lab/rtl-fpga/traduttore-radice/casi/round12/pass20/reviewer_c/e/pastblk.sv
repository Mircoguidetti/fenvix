module t_pastblk(input clk, input [7:0] a, output logic [7:0] o, output logic p); always_ff @(posedge clk) begin automatic logic [7:0] x = a ^ 8'h0f; o <= $past(x); p <= $rose(x[0]); end endmodule
