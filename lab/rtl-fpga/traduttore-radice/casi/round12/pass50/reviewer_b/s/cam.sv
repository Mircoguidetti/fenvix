module cam #(parameter N=SIZE, KW=20, DW=16, IW=$clog2(N))(input logic clk, rst_n, input logic wr, inv, flush, input logic [KW-1:0] wkey, lkey, ikey, input logic [DW-1:0] wdat, output logic hit, full, output logic [DW-1:0] rdat, output logic [IW-1:0] way);
  typedef struct packed { logic v; logic [IW-1:0] age; logic [KW-1:0] key; logic [DW-1:0] dat; } ent_t;
  ent_t e_q [N], e_d [N]; logic [N-1:0] m, v; logic [IW-1:0] vic; logic got;
  always_comb begin
    e_d = e_q; vic = '0; got = 1'b0; m = '0; rdat = '0; way = '0;
    for (int i = 0; i < N; i++) begin v[i] = e_q[i].v; m[i] = e_q[i].v && e_q[i].key == lkey; end
    for (int i = N-1; i >= 0; i--) if (m[i]) begin rdat = e_q[i].dat; way = IW'(i); end
    for (int i = 0; i < N; i++) if (!e_q[i].v && !got) begin vic = IW'(i); got = 1'b1; end
    if (!got) for (int i = 0; i < N; i++) if (e_q[i].age == IW'(N-1)) vic = IW'(i);
    if (|m) for (int i = 0; i < N; i++) if (e_q[i].v && e_q[i].age < e_q[way].age) e_d[i].age = e_q[i].age + 1'b1;
    if (|m) e_d[way].age = '0;
    if (inv) for (int i = 0; i < N; i++) if (e_q[i].key == ikey) e_d[i].v = 1'b0;
    if (wr) begin for (int i = 0; i < N; i++) if (e_d[i].age != IW'(N-1)) e_d[i].age += 1'b1; e_d[vic] = '{v: 1'b1, age: '0, key: wkey, dat: wdat}; end
    if (flush) foreach (e_d[i]) e_d[i].v = 1'b0;
  end
  assign hit = |m, full = &v;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) foreach (e_q[i]) e_q[i] <= '0; else e_q <= e_d;
endmodule
