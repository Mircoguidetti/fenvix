module sdff(input c, d, si, se, rn, output logic q); always_ff @(posedge c or negedge rn) if (!rn) q <= 0; else q <= se ? si : d; endmodule
module t(input clk, rn, se, si, input [3:0] d, output [3:0] q, output so); wire [4:0] ch; assign ch[0] = si; for (genvar i=0;i<4;i++) sdff f(clk, d[i], ch[i], se, rn, ch[i+1]); assign q = ch[4:1], so = ch[4]; endmodule
