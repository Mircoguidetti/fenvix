typedef struct packed { logic [7:0] c; logic [7:0] s; } cs_t;
module rmw_auto (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
cs_t m [128]; always_ff @(posedge clk) begin automatic cs_t t = m[{a, b, v}]; t.c += d[7:0]; if (t.c > 100) begin t.c = 0; t.s++; end m[{a, b, v}] <= t; y <= t; end
endmodule
