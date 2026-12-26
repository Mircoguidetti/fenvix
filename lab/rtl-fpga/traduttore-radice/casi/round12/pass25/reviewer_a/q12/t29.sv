
module t29(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
typedef struct {logic v; logic [6:0] d;} p_t; p_t r; logic [7:0] w; always_ff @(posedge clk) begin r.v <= c; r.d <= s; w <= {c, s[6:0]}; end assign y = {r.v, r.d}; assign e = w;
endmodule
