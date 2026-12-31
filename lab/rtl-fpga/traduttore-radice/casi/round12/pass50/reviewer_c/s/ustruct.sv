typedef struct { logic [7:0] x; logic signed [7:0] z; } u_t;
module ustruct (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
u_t s; always_ff @(posedge clk) begin s.x <= d[7:0]; s.z <= e[7:0]; end assign y = s.x + s.z;
endmodule
