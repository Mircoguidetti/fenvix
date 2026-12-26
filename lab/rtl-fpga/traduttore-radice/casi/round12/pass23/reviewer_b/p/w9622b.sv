module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct {logic [3:0] x; logic [7:0] z;} s_t; s_t s; always_ff @(posedge clk) begin if(b[0]) s.x<=a; if(b[0]) s.z<=s.x+a; if(!b[0]) s.z<=b; end assign y={s.x,s.z}; logic [3:0] p; logic [7:0] q; always_ff @(posedge clk) if(b[0]) begin p<=a; q<=p+a; end else q<=b; assign r={p,q};

endmodule
