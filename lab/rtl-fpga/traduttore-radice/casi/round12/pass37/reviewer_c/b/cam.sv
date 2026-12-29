module cam #(parameter int D=16, W=12) (input logic clk, rst_n, wr, inv, input logic [W-1:0] key, output logic hit, output logic [$clog2(D)-1:0] idx, output logic [$clog2(D)-1:0] victim);
  typedef struct packed {logic v; logic [W-1:0] t;} ent_t; ent_t e [D]; logic [D-1:0] m; logic [D-2:0] plru;
  always_comb begin foreach (m[i]) m[i] = e[i].v && e[i].t === key; hit = |m; idx = '0; for (int i=D-1;i>=0;i--) if (m[i]) idx = i[$clog2(D)-1:0]; end
  always_comb begin automatic int node = 0; for (int l=0;l<$clog2(D);l++) begin victim[$clog2(D)-1-l] = ~plru[node]; node = 2*node + 1 + (plru[node] ? 0 : 1); end end
  wire [$clog2(D)-1:0] tgt = hit ? idx : victim;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i=0;i<D;i++) e[i] <= '{default:'0}; plru<='0; end
    else begin if (inv && hit) e[idx].v <= 1'b0; else if (wr) begin e[tgt] <= '{v:1'b1, t:key}; end
      if (hit | wr) begin automatic int nd=0; for (int l=0;l<$clog2(D);l++) begin plru[nd] <= tgt[$clog2(D)-1-l]; nd = 2*nd+1+int'(tgt[$clog2(D)-1-l]); end end end
endmodule
