module t(input clk, input ck2, input d, output logic y, z, output w); always_ff @(posedge clk) y <= ck2; always_ff @(posedge ck2) z <= clk ^ d; assign w = clk ? y : z; endmodule
