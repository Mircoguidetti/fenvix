// wormhole output port with credits, 130 bit flits, two dimensional counters, round robin by double width trick
module v13 #(parameter P=5, V=2, W=130)(input logic clk, rst, input logic [P-1:0] iv, ilast, input logic [P-1:0][W-1:0] id, input logic [P-1:0][$clog2(V)-1:0] ivc, output logic [P-1:0] ir, output logic ov, output logic [W-1:0] od, output logic [$clog2(V)-1:0] ovc, input logic [V-1:0] cr);
  logic [V-1:0][2:0] c; logic [V-1:0] lock; logic [P-1:0] own [V]; logic [P-1:0] ptr, rq, gn; logic [2*P-1:0] dbl;
  always_comb begin for (int i=0;i<P;i++) rq[i] = iv[i] & (c[ivc[i]] != 0) & (~lock[ivc[i]] | own[ivc[i]][i]); dbl = {rq, rq} & ~({rq, rq} - (2*P)'(ptr)); gn = dbl[P-1:0] | dbl[2*P-1:P]; ir = gn; end
  always_ff @(posedge clk) begin ov <= |gn & ~rst; od <= '0; ovc <= '0; for (int i=0;i<P;i++) if (gn[i]) begin od <= id[i]; ovc <= ivc[i]; end
    if (rst) begin ptr <= 1; c <= {V{3'd4}}; lock <= 0; own <= '{default:0}; end else begin if (|gn) ptr <= {gn[P-2:0], gn[P-1]};
      for (int v=0;v<V;v++) begin automatic logic u = 0; for (int i=0;i<P;i++) if (gn[i] && ivc[i] == v) begin u = 1; lock[v] <= ~ilast[i]; own[v] <= P'(1) << i; end c[v] <= c[v] + 3'(cr[v] & (c[v] != 4 | u)) - 3'(u); end end end
endmodule
