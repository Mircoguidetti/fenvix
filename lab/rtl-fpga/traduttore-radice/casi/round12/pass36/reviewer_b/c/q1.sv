module q1(input clk, input rst, input [31:0] k, h, output logic [9:0] n, output logic hit);
always_ff @(posedge clk) if (rst) n <= 0; else if (k * h == {h[7:0], k[31:8]} + 32'h1357) n <= n + 1;
assign hit = n == 10'h3ff;
endmodule
