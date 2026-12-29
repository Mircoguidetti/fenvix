module t(input logic clk, input logic [19:0] a, b, c, output logic [2:0] y);
 always_ff @(posedge clk) if (a == b) y <= 1; else if (a == c) y <= 2; else if (a == 20'habcde) y <= 3; else if (a[19:4] == 16'habcd) y <= 4; else y <= 0;
endmodule
