package noc_pkg; localparam int NP=5, NV=4; typedef enum logic [1:0] {HEAD, BODY, TAIL, SINGLE} ft_e;
 typedef struct packed {ft_e ft; logic [2:0] out; logic [1:0] vc; logic [127:0] pl;} flit_t; typedef struct packed {logic v; flit_t f;} lnk_t;
 function automatic logic is_last(flit_t f); return f.ft inside {TAIL, SINGLE}; endfunction endpackage
module router import noc_pkg::*; (input logic clk, rst_n, input lnk_t [NP-1:0] in, output logic [NP-1:0][NV-1:0] cr_o, output lnk_t [NP-1:0] out, input logic [NP-1:0][NV-1:0] cr_i);
  flit_t [NP-1:0][NV-1:0][3:0] q; logic [NP-1:0][NV-1:0][2:0] n; logic [NP-1:0][NV-1:0][2:0] crd; logic [NP-1:0][NV-1:0] pop; logic [NP-1:0][4:0] ptr; logic [NP-1:0] lock; logic [NP-1:0][4:0] own;
  logic [NP-1:0][4:0] pick; logic [NP-1:0] hit;
  always_comb begin
    pop='0; pick='0; hit='0; out='0;
    for (int o=0;o<NP;o++) begin
      for (int k=0;k<NP*NV;k++) begin
        automatic int c = (int'(ptr[o]) + k) % (NP*NV); automatic int p = c / NV; automatic int v = c % NV;
        if (!hit[o] && n[p][v]!=0 && q[p][v][0].out==o && crd[o][v]!=0 && (!lock[o] || own[o]==5'(c))) begin hit[o]=1'b1; pick[o]=5'(c); end
      end
      if (hit[o]) begin pop[pick[o]/NV][pick[o]%NV] = 1'b1; out[o].v=1'b1; out[o].f = q[pick[o]/NV][pick[o]%NV][0]; end
    end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin n<='0; crd<={NP*NV{3'd4}}; ptr<='0; lock<='0; own<='0; q<='0; cr_o<='0; end else begin
    cr_o <= pop;
    for (int p=0;p<NP;p++) for (int v=0;v<NV;v++) begin
      automatic logic psh = in[p].v && in[p].f.vc==v; automatic logic [2:0] m = n[p][v] - 3'(pop[p][v]);
      if (pop[p][v]) for (int i=0;i<3;i++) q[p][v][i] <= q[p][v][i+1];
      if (psh && m<4) begin q[p][v][m[1:0]] <= in[p].f; m = m + 1; end
      n[p][v] <= m;
      crd[p][v] <= crd[p][v] - 3'(out[p].v && out[p].f.vc==v) + 3'(cr_i[p][v]);
      if (hit[p]) begin ptr[p] <= pick[p]==19 ? 0 : pick[p]+1; own[p] <= pick[p]; lock[p] <= !is_last(out[p].f); end
    end
  end
endmodule
