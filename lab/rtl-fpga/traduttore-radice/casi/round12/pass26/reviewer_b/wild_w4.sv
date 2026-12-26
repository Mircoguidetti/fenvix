module w4(input [3:0] i, input bit [2:0] n, output y, e);
 assign y = !(!!(i inside {n}));
 assign e = i != {1'b0, n};
endmodule
