module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] a, b; always_ff @(posedge clk) {a, b} <= {b, d}; always_comb {>>{o}} = a ^ b; endmodule
