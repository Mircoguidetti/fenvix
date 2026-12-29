typedef struct {logic [6:0] a; logic v;} st;

module ra_ff(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; real z [0:1]; always_ff @(posedge clk) z <= '{1.5,2.5}; endmodule
