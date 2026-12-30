// MoE/top-k with streaming merge: two sorted queues of structs in unpacked arrays, insertion at position, shift with loops from the top
module y1 #(parameter int K = 16) (input logic clk, rst, v, input logic signed [15:0] s, input logic [9:0] id, output logic [K-1:0][25:0] top, output logic [4:0] n, input logic pop);
  typedef struct packed {logic signed [15:0] s; logic [9:0] id;} e_t; e_t q [K]; logic [K-1:0] lt; logic [4:0] pos;
  always_comb begin for (int i = 0; i < K; i++) lt[i] = 5'(i) >= n || q[i].s < s; pos = 5'(K); for (int i = K-1; i >= 0; i--) if (lt[i]) pos = 5'(i); end
  always_ff @(posedge clk) if (rst) begin n <= 0; for (int i = 0; i < K; i++) q[i] <= '{s: -16'sd32768, id: '0}; end else if (pop) begin for (int i = 0; i < K-1; i++) q[i] <= q[i+1]; q[K-1] <= '{s: 16'sh8000, id: 0}; if (n != 0) n <= n - 1; end
    else if (v && pos < K) begin for (int i = K-1; i > 0; i--) if (5'(i) > pos) q[i] <= q[i-1]; q[pos[3:0]] <= '{s, id}; if (n < K) n <= n + 1; end
  always_comb foreach (top[i]) top[i] = q[i];
endmodule
