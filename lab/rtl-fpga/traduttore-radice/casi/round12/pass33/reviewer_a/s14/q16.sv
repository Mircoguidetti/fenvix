module t(input clk, input [1:0][3:0] a, output logic y); logic [3:0] p[2], q[2]; always_ff @(posedge clk) begin p <= '{a[0],a[1]}; q <= p; y <= p == q; end endmodule
