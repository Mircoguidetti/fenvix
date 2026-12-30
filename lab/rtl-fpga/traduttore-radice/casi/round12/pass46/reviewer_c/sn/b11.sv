module b11(input clk, input [3:0] a, b, output logic [3:0] g, output logic [7:0] y); // gray, bcd double dabble
always_comb begin y = '0; for (int i = 3; i >= 0; i--) begin if (y[3:0] >= 5) y[3:0] += 3; if (y[7:4] >= 5) y[7:4] += 3; y = {y[6:0], a[i]}; end end always_ff @(posedge clk) for (int i = 0; i < 4; i++) g[i] <= ^(b >> i); endmodule
