module t(input logic clk, st, input logic [511:0] m, input logic [255:0] iv, output logic [255:0] h, output logic rdy);
 logic [31:0] w [16]; logic [7:0][31:0] v; logic [6:0] r; function automatic logic [31:0] ror(logic [31:0] x, int n); return (x >> n) | (x << (32-n)); endfunction
 function automatic logic [31:0] k(logic [5:0] i); return 32'h428a2f98 * (i + 1) ^ {i, 26'h3a5}; endfunction
 logic [31:0] t1, t2, nw; always_comb begin t1 = v[0] + (ror(v[3],6)^ror(v[3],11)^ror(v[3],25)) + ((v[3]&v[2])^(~v[3]&v[1])) + k(r[5:0]) + w[0]; t2 = (ror(v[7],2)^ror(v[7],13)^ror(v[7],22)) + ((v[7]&v[6])^(v[7]&v[5])^(v[6]&v[5])); nw = w[0] + (ror(w[1],7)^ror(w[1],18)^(w[1]>>3)) + w[9] + (ror(w[14],17)^ror(w[14],19)^(w[14]>>10)); end
 always_ff @(posedge clk) if (st) begin v <= iv; r <= 0; foreach (w[i]) w[i] <= m[511-32*i -: 32]; end else if (!r[6]) begin v <= {t1+t2, v[7], v[6], v[5], v[4]+t1, v[3], v[2], v[1]}; w[0:14] <= w[1:15]; w[15] <= nw; r <= r + 1; end
 always_comb begin rdy = r[6]; for (int i=0;i<8;i++) h[32*i +: 32] = v[i] + iv[32*i +: 32]; end endmodule
