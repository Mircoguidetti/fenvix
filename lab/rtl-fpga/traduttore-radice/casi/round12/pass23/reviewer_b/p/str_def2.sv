module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [3:0] x; logic [7:0] z;} s_t; s_t s,t2; always_comb begin s='{default:'1,x:a}; t2='{default:1}; y={s,t2}; end assign r={a[3:0],8'hff,4'd1,8'd1};

endmodule
