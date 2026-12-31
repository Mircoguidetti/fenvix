module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 always_ff @(posedge clk) if (!rst_n) {q, r} <= '0; else {q, r} <= {r, d} + 16'(e);
endmodule
