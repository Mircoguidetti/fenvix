module t(input clk, input [7:0] d, input [7:0] z, output logic [7:0] y1, y2);
always_ff @(posedge clk) y1[3'(d >> z)] <= d[0];
always_ff @(posedge clk) y2 <= {d, d}[3'(d >> 3) +: 8];
endmodule
