// t - clk=2
typedef struct {logic [3:0] a; logic [7:0] b;} u_t; module t(input clk, input [1:0] i, input [7:0] d, output logic [11:0] y); u_t m[4]; always_ff @(posedge clk) begin m[i].a<=d[3:0]; m[i].b<=d; end assign y={m[~i].a,m[~i].b}; endmodule
