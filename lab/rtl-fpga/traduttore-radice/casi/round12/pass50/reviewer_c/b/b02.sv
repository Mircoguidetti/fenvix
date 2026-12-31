// vector permute unit: vrgather, slides, compress in a function with a packed struct result, lanes of 8/16/32 bits, VL and mask, tail agnostic
module b02 #(parameter int VB = `ifdef SZ `SZ `else 16 `endif) (input logic clk, input logic [2:0] op, input logic [1:0] sew, input logic [VB*8-1:0] a, b, vd, input logic [VB-1:0] m, input logic [$clog2(VB):0] vl, input logic [$clog2(VB)-1:0] off, output logic [VB*8-1:0] q);
  typedef struct packed { logic [VB-1:0][7:0] d; logic [VB-1:0] v; } res_t;
  localparam int L = $clog2(VB);
  function automatic res_t gather(input logic [VB-1:0][7:0] x, input logic [VB-1:0][7:0] ix, input logic [1:0] s);
    res_t r; int bytes; r = '0; bytes = 1 << s;
    for (int i = 0; i < VB; i++) begin
      logic [31:0] e, t; e = '0;
      for (int k = 0; k < 4; k++) if (k < bytes) e[8*k +: 8] = ix[(i & ~(bytes - 1)) | k];
      t = (e << s) + 32'(i & (bytes - 1));
      r.v[i] = 1'b1; r.d[i] = (e >= (VB >> s)) ? 8'h00 : x[t[L-1:0]];
    end
    return r;
  endfunction
  function automatic res_t compress(input logic [VB-1:0][7:0] x, input logic [VB-1:0] k);
    res_t r; int p; r = '0; p = 0;
    foreach (k[i]) if (k[VB-1-i]) begin r.d[p] = x[VB-1-i]; r.v[p] = 1; p++; end
    return r;
  endfunction
  res_t w; logic [VB-1:0] act;
  always_comb begin
    act = '0; for (int i = 0; i < VB; i++) act[i] = ((L+1)'(i >> sew) < vl) && (m[i >> sew] || op == 3'd4);
    case (op)
      3'd0: w = gather(a, b, sew == 3 ? 2'd2 : sew);
      3'd1: begin w.v = '1; w.d = (a << {off, 3'b0}) | ((VB*8)'(b) >> ((VB*8) - {24'b0, off, 3'b0})); end
      3'd2: begin w.v = '1; w.d = a >> {off, 3'b0}; end
      3'd3: begin for (int i = 0; i < VB; i++) w.d[i] = a[8*(VB-1-i) +: 8]; w.v = '1; end
      3'd4: w = compress(a, m);
      default: w = '{d: a, v: m};
    endcase
  end
  always_ff @(posedge clk) for (int i = 0; i < VB; i++) q[8*i +: 8] <= (act[i] && w.v[i]) ? w.d[i] : vd[8*i +: 8];
endmodule
