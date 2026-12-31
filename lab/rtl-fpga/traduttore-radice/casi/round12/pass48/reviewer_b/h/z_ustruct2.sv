module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 typedef struct {logic [7:0] x; logic v;} s_t; s_t s, n; always_comb begin n = s; if (en) n.x = d; n.v = we; end always_ff @(posedge clk) s <= n; assign q = s.x, r = s.v;
endmodule
