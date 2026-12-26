module rg2(input clk, input [32:0] v0, v2, input s, input [69:0] z, output logic o1, output logic [69:0] o2);  assign o2 = 0; always_ff @(posedge clk) o1 <= (({2{1'sh1}} % 70'h0) > v0); endmodule
