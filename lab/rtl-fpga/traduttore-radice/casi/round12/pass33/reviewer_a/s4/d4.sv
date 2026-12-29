typedef struct packed {logic signed [3:0] i; logic [3:0] r;} f_t;
module t(input clk, input f_t f, input [7:0] d, output logic [7:0] y); logic [7:0] m[0:3]; f_t g; always_ff @(posedge clk) begin g <= f; if (g.i >= 0 && g.i < 4) m[g.i] <= d; y <= m[f.r[1:0]]; end endmodule
