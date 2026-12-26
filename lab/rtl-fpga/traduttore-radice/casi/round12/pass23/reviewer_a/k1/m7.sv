//# m7
module t(input clk, input [7:0] a, output logic [31:0] o); logic [31:0] q; always_ff @(posedge clk) begin q[7:0] <= a; q[a[4:0] -: 1] <= 1; q[31:24] = 0; end assign o = q; endmodule
