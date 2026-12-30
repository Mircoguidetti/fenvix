module t04(input clk, rst, input [2:0] a, input [2:0] b, output logic [7:0] y); // two always blocks same vector diff bits + generate bits
 for (genvar i=0;i<8;i++) always_ff @(posedge clk or posedge rst) if (rst) y[i] <= i[0]; else if (a == i) y[i] <= 1'b1; else if (b == i) y[i] <= 1'b0; endmodule
