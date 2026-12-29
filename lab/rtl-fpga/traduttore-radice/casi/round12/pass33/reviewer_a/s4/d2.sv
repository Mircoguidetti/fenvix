typedef struct packed {logic signed [2:0] i; logic [4:0] r;} f_t;
module t(input clk, input f_t f, input [7:0] d, output logic [7:0] y); logic [7:0] m[0:7]; always_ff @(posedge clk) begin if (f.i >= 0) m[f.i] <= d; y <= m[f.r[2:0]]; end endmodule
