module sd_mux_chain(input clk, input [7:0] s, input [7:0] d, output [7:0] y); assign y = {s[7:1] & {7{1'b1}} | ~s[7:1] & y[6:0], d[0]} ^ (d & 8'hfe); endmodule
