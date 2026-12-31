//C clk=2 rst_n
// ECC protected memory with initial clear by a counter and scrubber
module f03(input clk, rst_n, input we, re, input [2:0] wa, ra, input [7:0] d, input [12:0] flip, output logic [7:0] q, output logic v, se, de, output logic rdy);
 function automatic [12:0] enc(input [7:0] x); logic [12:1] c; int k; c = '0; k = 0; for (int i = 1; i <= 12; i++) if ((i & (i - 1)) != 0) begin c[i] = x[k]; k++; end for (int p = 0; p < 4; p++) for (int i = 1; i <= 12; i++) if (i[p] && i != (1 << p)) c[1 << p] ^= c[i]; return {^c, c}; endfunction
 logic [12:0] m [8]; logic [12:0] r; logic [2:0] ic, ara; logic [3:0] syn; logic v1; logic [12:1] fx; logic sc; logic [2:0] sa;
 always_ff @(posedge clk) if (!rdy) m[ic] <= '0; else if (sc) m[sa] <= enc(q); else if (we) m[wa] <= enc(d) ^ flip;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ic <= 0; rdy <= 0; v1 <= 0; v <= 0; end else begin if (!rdy) begin ic <= ic + 1; rdy <= &ic; end v1 <= re & rdy; v <= v1; end
 always_ff @(posedge clk) begin if (re) begin r <= m[ra]; ara <= ra; end sc <= v1 & (syn != 0) & ^r; sa <= ara; end
 always_comb begin syn = 0; for (int i = 1; i <= 12; i++) if (r[i-1]) syn ^= i[3:0]; fx = r[11:0]; if (^r && syn != 0 && syn <= 12) fx[syn] = ~fx[syn]; end
 always_ff @(posedge clk) if (v1) begin automatic int k = 0; for (int i = 1; i <= 12; i++) if (!(i inside {1, 2, 4, 8})) begin q[k] <= fx[i]; k++; end se <= ^r; de <= ~^r & (syn != 0); end
endmodule
