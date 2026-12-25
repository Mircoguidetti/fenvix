module t(input signed [7:0] d, output logic y); assign y = d inside {[8'h10:8'hff]}; endmodule
