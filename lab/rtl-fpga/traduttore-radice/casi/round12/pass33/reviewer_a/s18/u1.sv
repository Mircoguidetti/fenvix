typedef struct packed {logic signed [2:0] i; logic [4:0] r;} f_t;
module t(input clk, input f_t [1:0] f, input [7:0] d, output logic [7:0] y); logic [7:0] m[0:7]; always_ff @(posedge clk) begin if (f[1].i >= 0) m[f[1].i] <= d; y <= m[f[0].r[2:0]]; end endmodule
