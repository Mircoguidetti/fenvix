module tff(input c, r, output logic q); always_ff @(negedge c or posedge r) if (r) q <= 0; else q <= ~q; endmodule
module t(input clk, rst, output [3:0] q, output logic [3:0] s); wire [4:0] x; assign x[0] = clk; for (genvar i=0;i<4;i++) begin : g tff f(.c(x[i]), .r(rst), .q(x[i+1])); end assign q = x[4:1]; always_ff @(posedge clk) s <= q; endmodule
