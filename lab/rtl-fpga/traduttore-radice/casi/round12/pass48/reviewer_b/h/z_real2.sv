module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 parameter real PER = 3.3; localparam integer DIV = 100.0 / PER; assign q = DIV; assign r = 0;
endmodule
