module k26(input clk, rst_n, input [7:0] d, output logic [7:0] q); // const, automatic var init, static local
always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else begin automatic logic [7:0] t = d; const automatic logic [7:0] k = 8'd3; t += k; q <= t; end endmodule
