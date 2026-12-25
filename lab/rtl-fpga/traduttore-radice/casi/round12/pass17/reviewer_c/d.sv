//--- ins1
module t(input [7:0] a, input signed [3:0] s, output logic y, z, w); assign y = a inside {s}; assign z = a inside {[s:8'hff]}; assign w = a == s; endmodule
//--- ins2
module t(input signed [3:0] a, input signed [7:0] b, input [7:0] c, output logic y, z, w); assign y = a inside {b, c}; assign z = a inside {[-2:8'h0f]}; assign w = a inside {b}; endmodule
//--- ins3
module t(input signed [3:0] a, output logic y, z); localparam [7:0] L = 8'h0f; assign y = a inside {L}; assign z = a inside {[L-1:L]}; endmodule
//--- cin1
module t(input [7:0] a, input signed [3:0] s, output logic [1:0] y); always_comb case (a) inside s: y = 1; [8'h20:8'h30]: y = 2; default: y = 0; endcase endmodule
//--- cin2
module t(input signed [3:0] s, input signed [7:0] b, output logic [1:0] y); always_comb case (s) inside b: y = 1; [8'h08:8'h0e]: y = 2; default: y = 0; endcase endmodule
//--- cin3
module t(input signed [3:0] s, input signed [7:0] b, output logic [1:0] y); always_comb case (s) inside [-3:-1]: y = 1; [8'h00:8'h03]: y = 2; default: y = 0; endcase endmodule
//--- dist
module t(input signed [3:0] s, output logic y, z); assign y = s inside {4'd15}; assign z = s inside {[4'd8:4'd15]}; endmodule
//--- cin4
module t(input signed [3:0] s, output logic y); always_comb case (s) inside [4'd8:4'd15]: y = 1; default: y = 0; endcase endmodule
//--- cin5
module t(input signed [7:0] s, output logic y); localparam logic [7:0] LO = 8'h80, HI = 8'hbf; always_comb case (s) inside [LO:HI]: y = 1; default: y = 0; endcase endmodule
//--- cin6
module t(input signed [7:0] s, output logic y); function automatic logic f(input signed [7:0] x); return x inside {[8'h80:8'hbf]}; endfunction assign y = f(s); endmodule
//--- genins
module t(input signed [7:0] s, output logic y); generate for (genvar i = 0; i < 1; i++) begin if (1) assign y = |{s inside {[8'h80:8'hbf]}}; end endgenerate endmodule
