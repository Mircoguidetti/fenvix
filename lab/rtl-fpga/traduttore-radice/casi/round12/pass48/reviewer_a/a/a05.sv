module t #(N=8)(input logic clk, rst_n, sft, en, input logic [N-1:0] req, input logic [N-1:0][7:0] w, output logic [N-1:0] gnt, output logic [2:0] idx, output logic v, output logic [7:0] cnt [N], output logic [9:0] tot);
  logic [2:0] ptr; logic [7:0] cr [N]; logic [9:0] acc; int j;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin ptr <= 0; for (int i = 0; i < N; i++) cr[i] <= '0; gnt <= 0; v <= 0; idx <= 0; tot <= 0; end
    else if (sft) begin ptr <= 0; for (int i = 0; i < N; i++) begin if (i > ptr) break; cr[i] <= w[i]; end end
    else begin gnt <= 0; v <= 0; acc = 0;
      for (int i = 0; i < N; i++) begin j = (int'(ptr) + i) % N; if (!en) break; if (req[j] && cr[j] != 0) begin gnt[j] <= 1; idx <= 3'(j); v <= 1; cr[j] <= cr[j] - 1; ptr <= 3'(j + 1); break; end end
      for (int i = 0; i < N; i++) begin if (acc > 400) break; if (!req[i]) continue; acc += cr[i]; if (en && acc[0]) continue; cr[i] <= cr[i] + w[i][1:0]; end tot <= acc; end end
  assign cnt = cr;
endmodule
