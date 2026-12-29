typedef struct packed {logic signed [3:0] i; logic [3:0] r;} f_t;
module t(input clk, input f_t f, input d, output logic [7:0] y); always_ff @(posedge clk) y[f.i] <= d; endmodule
