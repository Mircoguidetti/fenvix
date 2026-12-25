module t(input signed [7:0] d, output logic y); assign y = d inside {[0:8'd100]}; endmodule
