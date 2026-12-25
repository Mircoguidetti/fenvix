module t(input signed [7:0] d, input bit [7:0] a, b, output logic y); assign y = d inside {[a:b]}; endmodule
