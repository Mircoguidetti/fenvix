typedef struct {logic [6:0] a; logic v;} st;

module sq_comb(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; int z [$]; always_comb z = '{1,2}; endmodule
