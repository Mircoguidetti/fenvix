typedef struct {logic [6:0] a; logic v;} st;

module re_ff(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; real z ; always_ff @(posedge clk) z <= 1.5; endmodule
