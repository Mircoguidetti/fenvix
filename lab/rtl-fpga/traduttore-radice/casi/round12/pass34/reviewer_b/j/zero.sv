module t(input logic clk, rst, input logic [31:0] d, output logic z, output logic [31:0] q, output logic any, output logic all1);
 always_ff @(posedge clk) if (rst) q <= 0; else q <= d; assign z = q == 0, any = |d, all1 = &d;
endmodule
