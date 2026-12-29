typedef struct {logic [6:0] a; logic v;} st;

module st_field(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; st z ; assign z.a = d; always_ff @(posedge clk) z.v <= d[0]; endmodule
