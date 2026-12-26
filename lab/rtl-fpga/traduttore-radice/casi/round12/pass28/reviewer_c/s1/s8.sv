



























module s8(input clk, input int i, input [7:0] d, output logic [7:0] v[8]);
 always_ff @(posedge clk) if (i inside {[0:3]}) v[i] <= d;
 always_ff @(posedge clk) if (i inside {[4:7]}) v[i] <= d + 1;
endmodule
