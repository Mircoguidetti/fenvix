
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
typedef struct {logic [7:0] a; logic v;} u_t; u_t u [4]; always_ff @(posedge clk) begin u[i[1:0]].a <= a[7:0]; u[j[1:0]].v <= en; end assign y = {u[0].v, u[3].a};
endmodule
