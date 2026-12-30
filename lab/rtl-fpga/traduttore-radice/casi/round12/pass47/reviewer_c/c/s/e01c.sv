// issue queue wakeup + select with arrays of bits, picks written at places that change, read back
module e01c #(parameter int Q = 64, F = 8) (input logic clk, rst, input logic [Q-1:0] rdy, input logic [Q-1:0][2:0] cls, output logic [F-1:0][5:0] pk, output logic [F-1:0] pv, output logic [Q-1:0] left);
  logic tk [Q]; logic [5:0] st; logic [4:0] n [8]; logic use_ [F][8];
  always_comb begin int j; tk = '{default: 0}; n = '{default: '0}; use_ = '{default: 0}; pk = '0; pv = '0;
    for (int f = 0; f < F; f++) begin for (int i = 0; i < Q; i++) begin j = (int'(st) + i) % Q; if (rdy[j] && !tk[j] && n[cls[j]] < 2 && !use_[f][cls[j]]) begin tk[j] = 1; n[cls[j]] = n[cls[j]] + 1; use_[f][cls[j]] = 1; pk[f] = j[5:0]; pv[f] = 1; break; end end end
    for (int i = 0; i < Q; i++) left[i] = rdy[i] && !tk[i]; end
  always_ff @(posedge clk) if (rst) st <= 0; else st <= st >= Q-1 ? 0 : st + 1;
endmodule
