module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w15(input clk, input [1:0] p, q, input [7:0] d, output logic [7:0] o); typedef struct {logic [7:0] a [4]; logic v;} s_t; logic [7:0] m [3:0]; s_t s; always_ff @(posedge clk) begin s.a[p+1] <= d; end assign o = s.a[p]; endmodule
