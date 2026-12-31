module s2 (input [7:0] d, output reg [7:0] y, z); always @(d[3:0]) y = d[3:0] + 1; always @(d[7], d[6:5]) z = {d[7], d[6:5]}; endmodule
