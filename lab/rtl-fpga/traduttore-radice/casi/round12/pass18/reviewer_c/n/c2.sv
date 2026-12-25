module t(input clk, input signed [30:0] i31s, output [6:0] n, output o); assign n = $countones((i31s >= ('1))); assign o = i31s >= '1; endmodule
