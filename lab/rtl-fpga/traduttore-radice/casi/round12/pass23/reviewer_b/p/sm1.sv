module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct {logic [3:0] x; logic [7:0] z;} s_t; s_t s; always_ff @(posedge clk) begin s.x<=a; s.z<=s.x+b; end assign y=s.z; assign r=0;

endmodule
