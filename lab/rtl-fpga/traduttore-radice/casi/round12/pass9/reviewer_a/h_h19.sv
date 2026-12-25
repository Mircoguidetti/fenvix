module t(input clk, input [31:0] a, input [4:0] s, output logic [31:0] rl, rr, sl); assign rl = (a << s) | (a >> (32 - s)); assign rr = {a,a} >> s; assign sl = $signed(a) >>> s; endmodule
