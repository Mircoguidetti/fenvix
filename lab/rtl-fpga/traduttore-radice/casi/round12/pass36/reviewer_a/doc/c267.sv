module t(input logic clk, input logic [7:0] data, output logic [7:0] q); typedef struct { logic [7:0] data; logic v; } u_t; u_t u; always_ff @(posedge clk) q <= data; endmodule
