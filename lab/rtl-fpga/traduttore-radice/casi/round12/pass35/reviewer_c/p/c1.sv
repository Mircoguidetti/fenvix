module t(input [1:0] ck, input [3:0] a, output logic [3:0] y, z); always @(posedge ck[0]) y <= a; always @(posedge ck[1]) z <= y; endmodule
