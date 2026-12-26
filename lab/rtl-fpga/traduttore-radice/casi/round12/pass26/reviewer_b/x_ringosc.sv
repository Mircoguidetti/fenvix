//C clk=2
module ringosc(input clk, input s, r, en, d, output q, qn, ql); nor (q, r, qn); nor (qn, s, q); wire a, b; assign ql = en ? d : ql; endmodule
