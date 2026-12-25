module t(input clk, input rst_n, input we, input [5:0] wa, input [31:0] key, input inv, output logic hit, output logic [5:0] idx, output logic full);
  logic [31:0] k[64]; logic [63:0] v, m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) v <= 0; else begin if (we) begin k[wa] <= key; v[wa] <= 1; end if (inv) v <= v & ~m; end
  always_comb begin for (int i = 0; i < 64; i++) m[i] = v[i] && k[i] == key; hit = |m; idx = 0; for (int i = 63; i >= 0; i--) if (m[i]) idx = 6'(i); full = &v; end
endmodule
