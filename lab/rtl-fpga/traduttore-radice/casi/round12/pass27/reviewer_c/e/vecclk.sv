module top(input [1:0] ck, input [7:0] a, output logic [7:0] y, z); always_ff @(posedge ck[0]) y <= a; always_ff @(posedge ck[1]) z <= y; endmodule
