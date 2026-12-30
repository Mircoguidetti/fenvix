// tcam + aging + free list, one hot to binary, unusual processes: always_comb on slices of the same vector, several always_ff on parts of a struct
module v31 #(parameter N=12)(input logic clk, rst_n, input logic [1:0] op, input logic [9:0] key, msk, output logic hit, output logic [3:0] idx, output logic full, output logic [3:0] fr, output logic [N-1:0] old);
  typedef struct packed { logic v; logic [9:0] k, m; logic [2:0] age; } e_t; e_t [N-1:0] t; logic [N-1:0] h, f; logic [N:0] c; assign c[0] = 0;
  for (genvar i=0;i<N;i++) begin : g assign h[i] = t[i].v && ((t[i].k ^ key) & t[i].m) == 0; assign f[i] = ~t[i].v & ~c[i]; assign c[i+1] = c[i] | ~t[i].v; assign old[i] = &t[i].age;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) t[i].v <= 0; else if (op == 1 && f[i]) t[i].v <= 1; else if (op == 2 && h[i]) t[i].v <= 0;
    always_ff @(posedge clk) if (op == 1 && f[i]) {t[i].k, t[i].m} <= {key & msk, msk};
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) t[i].age <= 0; else if (op == 1 && f[i] || h[i]) t[i].age <= 0; else if (!(&t[i].age)) t[i].age <= t[i].age + 3'd1; end
  function automatic logic [3:0] enc(logic [N-1:0] x); enc = 0; for (int i=0;i<N;i++) enc |= {4{x[i]}} & 4'(i); endfunction
  assign hit = |h, idx = enc(h & (~h + 1'b1)), full = c[N], fr = enc(f);
endmodule
