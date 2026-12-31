// memory of N words made of latches, write data kept by a register, one enable for each word
module t43 #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, rst_n, input logic we, input logic [$clog2(N)-1:0] wa, input logic [31:0] d, input logic [$clog2(N)-1:0] ra, output logic [31:0] q);
  logic [31:0] dq; logic [N-1:0] en, gl; logic [31:0] m [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dq <= 0; else if (we) dq <= d;
  for (genvar i = 0; i < N; i++) begin : g always_latch if (!clk) en[i] = we && wa == i; assign gl[i] = clk & en[i]; always_latch if (gl[i]) m[i] = dq; end assign q = m[ra];
endmodule
