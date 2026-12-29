
module t(input clk, input [63:0] a, b, input s, output logic [127:0] y, output logic [63:0] hi, output logic ov); always_ff @(posedge clk) begin y <= s ? 128'($signed(a)) * 128'($signed(b)) : a * b; hi <= y[127:64]; ov <= y[127:64] != {64{y[63]}}; end endmodule
