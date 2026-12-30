// bitonic sorter of 64 keys with payload in always_comb over an unpacked array of structs, swap by a function returning a struct
module t09 #(parameter N = 64) (input logic clk, input logic [N-1:0][23:0] x, output logic [N-1:0][23:0] y); typedef struct packed {logic [15:0] k; logic [7:0] p;} e_t; e_t a [N];
  always_comb begin for (int i = 0; i < N; i++) a[i] = x[i];
    for (int k = 2; k <= N; k = k * 2) for (int j = k / 2; j > 0; j = j / 2) for (int i = 0; i < N; i++) if ((i & j) == 0 && i + j < N) begin automatic logic up = (i & k) == 0; if ((a[i].k > a[i+j].k) == up) begin automatic e_t t = a[i]; a[i] = a[i+j]; a[i+j] = t; end end end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) y[i] <= a[i];
endmodule
