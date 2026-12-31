module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 typedef struct {logic [7:0] x; logic [7:0] y[2];} s_t; s_t s; always_ff @(posedge clk) begin s.x <= d; s.y[a[0]] <= e; end assign q = s.x, r = s.y[b[0]];
endmodule
