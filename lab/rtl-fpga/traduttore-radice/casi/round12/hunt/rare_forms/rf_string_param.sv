module rf_string_param(input clk, input a, output [15:0] q); parameter M = "ab"; assign q = a ? M : "c"; endmodule
