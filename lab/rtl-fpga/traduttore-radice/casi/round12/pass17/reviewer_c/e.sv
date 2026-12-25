//--- r1
module t(input [7:0] d, output logic y); assign y = $signed(d) inside {[8'h10:8'hff]}; endmodule
//--- r2
module t(input signed [7:0] d, output logic y); assign y = d inside {[8'h10:8'hff]}; endmodule
//--- r3
module t(input signed [7:0] d, output logic y); always_comb begin y = 0; if (d inside {8'h33, [8'h10:8'hff]}) y = 1; end endmodule
//--- r4
module t(input signed [7:0] d, output logic y); always_comb begin y = 0; if (d inside {[8'h10:8'hff]}) y = 1; end endmodule
//--- r5
module t(input signed [7:0] d, output logic y); always_comb begin y = 0; if (d inside {8'h33, [8'h80:8'hff]}) y = 1; end endmodule
//--- r6
module t(input signed [7:0] d, output logic y); localparam [7:0] A = 8'h80, B = 8'hbf; assign y = d inside {[A:B]}; endmodule
//--- r7
module t(input signed [7:0] d, input bit [7:0] a, b, output logic y); assign y = d inside {[a:b]}; endmodule
//--- r8
module t(input signed [7:0] d, input [7:0] a, output logic y, z); assign y = d >= a; assign z = d >= 8'h80; endmodule
//--- r9
module t(input signed [7:0] d, output logic y); assign y = d inside {[0:8'd100]}; endmodule
