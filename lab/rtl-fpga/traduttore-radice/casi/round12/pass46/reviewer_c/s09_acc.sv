// accumulator buffer: 64 columns x 1024 rows x 32 bits, add on write, two ports, forwarding, each column a memory made by generate
module s09 #(parameter C = 64, R = 1024) (input logic clk, rst_n, v, add, input logic [$clog2(R)-1:0] wa, ra, input logic re, input logic signed [C-1:0][31:0] d, input logic [C-1:0] m, output logic rv, output logic signed [C-1:0][31:0] q);
  logic v1, a1, v2; logic [$clog2(R)-1:0] w1, w2; logic [C-1:0] m1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {v1, v2, rv} <= '0; else begin v1 <= v; v2 <= v1; rv <= re; end always_ff @(posedge clk) begin a1 <= add; w1 <= wa; w2 <= w1; m1 <= m; end
  for (genvar c = 0; c < C; c++) begin : g logic signed [31:0] mem [R], o, d1, s2; logic signed [31:0] base, s; logic mw;
    always_ff @(posedge clk) begin o <= mem[wa]; d1 <= $signed(d[c]); s2 <= s; mw <= v1 & m1[c]; if (v1 && m1[c]) mem[w1] <= s; if (re) q[c] <= mem[ra]; end
    assign base = v2 && mw && w2 == w1 ? s2 : o; logic signed [32:0] t; assign t = 33'(d1) + (a1 ? 33'(base) : 33'sd0); assign s = t[32] ^ t[31] ? {t[32], {31{~t[32]}}} : t[31:0]; end
endmodule
