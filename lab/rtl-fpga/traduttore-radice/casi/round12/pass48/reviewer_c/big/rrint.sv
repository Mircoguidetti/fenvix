module t #(parameter NB = 16, NP = 16, L = $clog2(NP), B = $clog2(NB)) (input logic clk, rst_n, input logic [NP-1:0] rq, input logic [NP-1:0][B-1:0] ad, output logic [NB-1:0][NP-1:0] g, output logic [NP-1:0] gnt);
  logic [L-1:0] ptr [NB]; logic [NB-1:0][NP-1:0] bg;
  for (genvar b = 0; b < NB; b++) begin : gb
    always_comb begin bg[b] = '0; for (int k = 0; k < NP; k++) begin int j; j = (k + int'(ptr[b])) % NP; if (rq[j] && ad[j] == b && bg[b] == 0) bg[b][j] = 1'b1; end end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr[b] <= '0; else if (|bg[b]) ptr[b] <= ptr[b] + 1'b1; end
  always_comb begin gnt = '0; for (int b = 0; b < NB; b++) gnt |= bg[b]; end
  always_ff @(posedge clk) g <= bg;
endmodule
