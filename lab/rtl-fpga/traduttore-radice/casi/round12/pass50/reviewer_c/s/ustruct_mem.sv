typedef struct { logic [7:0] m [4]; logic [1:0] p; } u_t;
module ustruct_mem (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
u_t s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s.p <= 0; else if (v) begin s.m[s.p] <= d[7:0]; s.p <= s.p + 1; end assign y = s.m[a[1:0]];
endmodule
