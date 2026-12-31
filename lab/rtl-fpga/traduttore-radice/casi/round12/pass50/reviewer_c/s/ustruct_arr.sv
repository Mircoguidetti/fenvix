typedef struct { logic [7:0] x; logic [7:0] z; } u_t;
module ustruct_arr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
u_t s [8]; always_ff @(posedge clk) begin if (v) begin s[a].x <= d[7:0]; s[a].z <= e[7:0]; end y <= {s[b].x, s[b].z}; end
endmodule
