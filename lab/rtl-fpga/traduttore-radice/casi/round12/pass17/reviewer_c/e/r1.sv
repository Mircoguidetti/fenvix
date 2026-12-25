module t(input [7:0] d, output logic y); assign y = $signed(d) inside {[8'h10:8'hff]}; endmodule
