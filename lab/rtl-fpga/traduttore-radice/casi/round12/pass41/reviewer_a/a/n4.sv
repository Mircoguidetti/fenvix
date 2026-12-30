module h1(input logic [3:0] en, input logic [31:0] d, output logic [9:0] s); always_comb begin s = 0; for (int i = 0; i < 4; i++) begin if (!en[i]) continue; s += d[i*8 +: 8]; end end endmodule
module h2(input logic [3:0] en, input logic [31:0] d, output logic [7:0] s); always_comb begin s = 0; for (int i = 0; i < 4; i++) if (en[i]) begin s = d[i*8 +: 8]; break; end end endmodule
module h3(input logic [3:0] en, input logic [31:0] d, output logic [7:0] s); always_comb begin s = 0; for (int i = 0; i < 4; i++) begin if (en[i]) break; s ^= d[i*8 +: 8]; end end endmodule
module h4(input logic clk, input logic [3:0] be, input logic [31:0] d, output logic [31:0] q); always_ff @(posedge clk) for (int i = 0; i < 4; i++) begin if (!be[i]) continue; q[i*8 +: 8] <= d[i*8 +: 8]; end endmodule
module h5(input logic [31:0] d, output logic [7:0] s); function automatic logic [7:0] pick(input logic [31:0] x, input int unsigned k); return x[k*8 +: 8]; endfunction always_comb begin s = 0; for (int i = 0; i < 4; i++) s ^= pick(d, i); end endmodule
module h6(input logic [31:0] d, output logic [7:0] s); function automatic logic [7:0] pick(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction always_comb begin s = 0; for (int i = 0; i < 4; i++) s ^= pick(d, i); end endmodule
module h7(input logic [31:0] d, output logic [7:0] s); always_comb begin int k; s = 0; k = 0; repeat (4) begin s ^= d[k +: 8]; k += 8; end end endmodule
module h8(input logic [31:0] d, input logic [1:0] m, output logic [7:0] s); int k; always_comb begin k = m * 8; s = d[k +: 8]; end endmodule
module h9(input logic [31:0] d, output logic [7:0] s); always_comb begin s = 0; for (int i = 3; i >= 0; i--) begin if (s[0]) continue; s ^= d[i*8 +: 8]; end end endmodule
module h10(input logic [31:0] d, output logic [7:0] s); always_comb begin int i; s = 0; for (i = 0; i < 4; i++) s ^= d[i*8 +: 8]; end endmodule
module h11(input logic [31:0] d, output logic [7:0] s); always_comb begin s = 0; for (int i = 0, k = 0; i < 4; i++, k += 8) s ^= d[k +: 8]; end endmodule
