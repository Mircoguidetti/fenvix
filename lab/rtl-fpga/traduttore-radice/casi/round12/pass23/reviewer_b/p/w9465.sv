module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [3:0] x; logic [3:0] z;} s_t; typedef struct {logic [3:0] x=5; logic [7:0] z=8'h33;} u_t; u_t q; always_ff @(posedge clk) begin q.x<=q.x+1; q.z<=q.z+a; end assign y={q.x,q.z}; logic [3:0] p=5; logic [7:0] g=8'h33; always_ff @(posedge clk) begin p<=p+1; g<=g+a; end assign r={p,g};

endmodule
