typedef struct {logic [6:0] a; logic v;} st;

module sr_func(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; shortreal z ; function automatic int f(input shortreal x ); return 1; endfunction logic [31:0] g; always_comb g = f(z); endmodule
