module t(input clk, input [8:0] d, input [2:0] a, output logic [7:0] m[8]); logic c; always_ff @(posedge clk) {c, m[a+1]} <= d; endmodule
