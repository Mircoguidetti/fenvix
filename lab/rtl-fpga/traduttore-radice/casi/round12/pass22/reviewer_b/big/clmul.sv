module t(input clk, input [63:0] a,b, output logic [127:0] y); always_ff @(posedge clk) begin y=0; for (int i=0;i<64;i++) if (b[i]) y=y^({64'd0,a}<<i); end endmodule
