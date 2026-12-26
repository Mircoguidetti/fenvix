
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic y; always_ff @(posedge clk) begin y <= 0; unique if (a[0]) y <= 1; else if (a[1]) y <= b[0]; end assign o = y; logic z; always_ff @(posedge clk) z <= a[0] | a[1] & b[0]; assign e = z;
endmodule
