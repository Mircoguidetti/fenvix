typedef struct packed {logic signed [2:0] i; logic [4:0] r;} f_t;
module t(input clk, input f_t f, input [7:0] d, output logic [7:0] y); logic [7:0] m[-4:3]; always_ff @(posedge clk) begin m[f.i] <= d; y <= m[signed'(f.r[2:0])]; end endmodule
