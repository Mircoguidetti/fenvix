// FP32 multiply-add style normaliser with casez lzc and shift registers; SECDED decode; popcount tree by generate recursion
module pct #(parameter int N = 64) (input logic [N-1:0] x, output logic [$clog2(N+1)-1:0] c); if (N == 1) assign c = x; else begin : g localparam int H = N / 2; logic [$clog2(H+1)-1:0] a; logic [$clog2(N-H+1)-1:0] b; pct #(H) u (.x(x[H-1:0]), .c(a)); pct #(N-H) v (.x(x[N-1:H]), .c(b)); assign c = a + b; end endmodule
module e06 (input logic clk, input logic [31:0] a, b, c, output logic [31:0] y, input logic [99:0] m, output logic [6:0] pc, output logic [6:0] pr);
  logic [6:0] pq; pct #(100) p (.x(m), .c(pq)); always_ff @(posedge clk) pc <= pq;
  typedef struct packed {logic s; logic [7:0] e; logic [22:0] f;} f_t; f_t fa, fb, fc; logic [47:0] pm; logic signed [9:0] pe, ed; logic ps, gs; logic [75:0] x, z; logic [76:0] su; logic [6:0] lz; logic [9:0] sh; 
  always_comb begin fa = a; fb = b; fc = c; pm = {|fa.e, fa.f} * {|fb.e, fb.f}; pe = 10'(fa.e) + 10'(fb.e) - 10'd127; ps = fa.s ^ fb.s; ed = pe - $signed({2'b0, fc.e}); x = {1'b0, pm, 27'b0}; z = {2'b0, |fc.e, fc.f, 50'b0}; sh = ed[9] ? -ed : ed; if (ed[9]) x = sh > 75 ? '0 : x >> sh[6:0]; else z = sh > 75 ? '0 : z >> sh[6:0]; 
   gs = ps; if (ps == fc.s) su = x + z; else if (x >= z) su = x - z; else begin su = z - x; gs = fc.s; end lz = 0; casez (su[76:61]) 16'b1???????????????: lz = 0; 16'b01??????????????: lz = 1; 16'b001?????????????: lz = 2; 16'b0001????????????: lz = 3; default: begin lz = 77; for (int i = 0; i < 77; i++) if (su[i]) lz = 7'(76 - i); end endcase end
  always_comb begin pr = 7'd100; priority casez (m) default: for (int i = 99; i >= 0; i--) if (m[i]) begin pr = 7'(99 - i); break; end endcase end
  wire [76:0] nm = su << lz; wire signed [10:0] e2 = 11'(ed[9] ? $signed({2'b0, fc.e}) : pe) + 11'sd2 - 11'(lz);
  always_ff @(posedge clk) y <= su == 0 || e2 <= 0 ? '0 : e2 > 254 ? {gs, 8'hff, 23'b0} : {gs, e2[7:0], nm[75:53]} + 32'(nm[52] && (nm[53] || nm[51:0] != 0));
endmodule
