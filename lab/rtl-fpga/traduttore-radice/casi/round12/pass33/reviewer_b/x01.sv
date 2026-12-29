module cnt_sva(input clk, rst, input [3:0] q); property p; @(posedge clk) disable iff (rst) q != 4'hf; endproperty a: assert property (p); endmodule
module cnt(input clk, rst, en, output var logic [3:0] q); let mx(a, b) = a > b ? a : b; always_ff @(posedge clk) if (rst) q <= '0; else if (en) q <= q == 4'd11 ? 4'd0 : mx(q, 4'd2) + 4'd1; endmodule
bind cnt cnt_sva u_sva(.clk, .rst, .q);
module t(input clk, rst, en, input [7:0] d, output logic [3:0] q, output logic [7:0] s, m, output logic [15:0] r); cnt c(.*); typedef struct { logic [7:0] lo, hi; } up_t; logic [7:0] a_lo, a_hi;
 function void split(input logic [7:0] x, output logic [7:0] l, h); l = x & 8'h0f; h = x >> 4; endfunction always_comb split(d, a_lo, a_hi); always_ff @(posedge clk) begin s <= a_lo + a_hi; unique0 case (q) 1, 2: m <= d; 3: m <= m << 1; endcase end
 task automatic upd(ref logic [15:0] v, input logic [7:0] k); v = {v[7:0], v[15:8] ^ k}; endtask always_ff @(posedge clk) if (rst) r = 16'h1; else upd(r, d); endmodule
