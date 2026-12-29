module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] r); logic [3:0] w [0:1] = '{4'd6, 4'd9}; for (genvar i=0;i<2;i++) s u(.clk, .d(d+4'(i)), .q(w[i])); assign o = w[1]; always @(w[1]) r = r + 1; endmodule
