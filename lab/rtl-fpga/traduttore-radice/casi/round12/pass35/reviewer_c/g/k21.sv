module t(input clk, input [3:0] a, output logic [3:0] y); typedef struct {logic [3:0] a; logic [1:0] k;} s; s x[2]; always_ff @(posedge clk) begin x[a[0]].a <= a; y <= x[a[1]].a; end endmodule
