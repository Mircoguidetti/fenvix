module t(input clk, input [3:0] a, output logic [3:0] y); typedef struct {logic [3:0] a; int k;} st; st s; always_ff @(posedge clk) begin y <= a; end endmodule
