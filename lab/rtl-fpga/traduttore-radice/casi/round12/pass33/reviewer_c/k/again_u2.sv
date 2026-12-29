module t(input clk, input [7:0] d, input [7:0] z, output logic [7:0] y1, y2);
assign y1 = 8'(3'(d / z));
always_ff @(posedge clk) y2 <= 3'(d >> 3) + 8'd1;
endmodule
