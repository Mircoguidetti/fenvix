module q(input logic clk, input logic rst_n, input logic [3:0] x, output logic [1:0] o0);
  typedef enum logic [1:0] { A = 2'd1, B = 2'd2, C = 2'd3 } t;
  t s, n;
  always_comb begin n = s; unique case (s) A: if (x[0]) n = B; B: if (x[1]) n = C; C: if (x[2]) n = A; default: n = A; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= A; else s <= n;
  assign o0 = s;
endmodule
