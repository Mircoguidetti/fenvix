// the same with 9 bits: a register, compared with 65 numbers. 64 numbers have no note
module F1d #(parameter int N = 64) (input logic clk, input logic [8:0] d, input logic [N-1:0] m, output logic [N-1:0] y);
  logic [8:0] r; always_ff @(posedge clk) r <= d; for (genvar i = 0; i < N; i++) assign y[i] = m[i] & r == 9'(i);
endmodule
