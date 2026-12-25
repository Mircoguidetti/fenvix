module t(input clk, input rst, set, input d, output logic q, qn); always_ff @(posedge clk or posedge rst or posedge set) if (rst) q <= 0; else if (set) q <= 1; else q <= d; assign qn = ~q; endmodule
