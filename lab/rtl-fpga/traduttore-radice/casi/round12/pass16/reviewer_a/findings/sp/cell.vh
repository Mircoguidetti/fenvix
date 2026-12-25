module cellx(input a, output y); assign y = ~a; specify (a => y) = 3; endspecify endmodule
