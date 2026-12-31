//TOP t
module t(input clk, input [511:0] d, input [63:0][5:0] sel, input [63:0] z, output logic [511:0] q, output logic [9:0] pc); always_ff @(posedge clk) begin for (int i=0;i<64;i++) q[8*i +: 8] <= z[i] ? 8'd0 : d[8*sel[i] +: 8]; pc <= $countones(d); end endmodule
