`define BODY logic [3:0] y; always_ff @(posedge clk) for (int i = 0; i < 4; i++) y[i] <= $rose(a[i]); assign o = y; logic [3:0] p, z; always_ff @(posedge clk) begin p <= a; z <= a & ~p; end assign e = z;
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
