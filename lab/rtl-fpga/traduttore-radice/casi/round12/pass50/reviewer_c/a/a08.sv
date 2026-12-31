// out of order completion unit: tags, per thread head pointers, struct with nested arrays, multi dimensional foreach, wide payload, casez on packed state
module a08 #(parameter int T = 4, D = 8, P = 128) (input logic clk, rst_n, input logic av, input logic [$clog2(T)-1:0] at, output logic [$clog2(T*D)-1:0] atag, output logic ar, input logic [1:0] cv, input logic [1:0][$clog2(T*D)-1:0] ct, input logic [1:0][P-1:0] cd, input logic [1:0] cerr, output logic [T-1:0] ov, output logic [T-1:0][P-1:0] od, output logic [T-1:0] oe, input logic [T-1:0] ordy);
  typedef struct packed { logic val, done, err; } ent_t; ent_t [D-1:0] e [T]; logic [$clog2(D)-1:0] hd [T], tl [T]; logic [$clog2(D):0] n [T];
  logic [P-1:0] pay [T*D];
  assign ar = n[at] != ($clog2(D)+1)'(D), atag = {at, tl[at]};
  always_comb foreach (ov[i]) begin ov[i] = e[i][hd[i]].val & e[i][hd[i]].done; oe[i] = e[i][hd[i]].err; od[i] = pay[{i[$clog2(T)-1:0], hd[i]}]; end
  always_ff @(posedge clk) for (int k = 0; k < 2; k++) if (cv[k]) pay[ct[k]] <= cd[k];
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) foreach (hd[i]) begin hd[i] <= '0; tl[i] <= '0; n[i] <= '0; e[i] <= '0; end
    else begin
      for (int k = 0; k < 2; k++) if (cv[k]) begin automatic logic [$clog2(T)-1:0] th = ct[k][$clog2(D) +: $clog2(T)]; e[th][ct[k][$clog2(D)-1:0]].done <= 1; e[th][ct[k][$clog2(D)-1:0]].err <= cerr[k]; end
      foreach (hd[i]) begin
        automatic logic pu = av && ar && at == i, po = ov[i] && ordy[i];
        if (pu) begin e[i][tl[i]] <= '{val: 1, default: 0}; tl[i] <= tl[i] + 1; end
        if (po) begin e[i][hd[i]].val <= 0; hd[i] <= hd[i] + 1; end
        unique case ({pu, po}) 2'b10: n[i] <= n[i] + 1; 2'b01: n[i] <= n[i] - 1; default: ; endcase
      end
    end
endmodule
