typedef struct {logic [6:0] a; logic v;} st;

module sa_tern(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; st z [0:1], w [0:1]; assign z = d[0] ? w : w; endmodule
