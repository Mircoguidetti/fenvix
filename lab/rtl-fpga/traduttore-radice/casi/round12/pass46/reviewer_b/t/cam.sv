module cam #(E=128, K=48) (input clk, rst, we, input [$clog2(E)-1:0] wa, input [K-1:0] k, m, input wv, input [K-1:0] q, output logic hit, output logic [$clog2(E)-1:0] a, output logic mult);
 typedef struct packed {logic v; logic [K-1:0] k, m;} e_t; e_t [E-1:0] t; logic [E-1:0] h;
 always_ff @(posedge clk) if (rst) for (int i=0;i<E;i++) t[i].v <= 0; else if (we) t[wa] <= '{wv, k, m};
 always_comb begin a = '0; mult = 0; hit = 0; for (int i=0;i<E;i++) begin h[i] = t[i].v && ((t[i].k ^ q) & t[i].m) == 0; if (h[i]) begin mult |= hit; if (!hit) a = i; hit = 1; end end end
endmodule
