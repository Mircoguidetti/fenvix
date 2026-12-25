module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic q, qn; assign q = ~(p[0] | qn); assign qn = ~(p[1] | q); always_ff @(posedge clk) o<={6'b0,q,qn}; endmodule
