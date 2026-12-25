module t(input clk, input [7:0] a, output logic [7:0] o); typedef struct {logic [7:0] x; logic y;} s; s r; always_ff @(posedge clk) begin r.x <= a; r.y <= a[0]; o <= r.y ? r.x : 0; end endmodule
