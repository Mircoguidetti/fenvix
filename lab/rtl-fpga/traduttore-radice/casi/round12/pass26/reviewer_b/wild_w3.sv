module w3(input [3:0] i, input bit [2:0] n, output y, e);
 assign y = {1'b0, !(i inside {n})} == 2'd1;
 assign e = i != {1'b0, n};
endmodule
