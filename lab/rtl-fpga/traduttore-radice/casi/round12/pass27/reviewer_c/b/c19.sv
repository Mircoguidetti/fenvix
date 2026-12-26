module top(input [1:0] ck, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 always_ff @(posedge ck[0]) y <= a; always_ff @(posedge ck[1] iff ck[0]) z <= y;
endmodule
