module k1(input clk, input [7:0] a, b, input [15:0] n, input [4:0] s, output logic [15:0] y, output logic [31:0] z);
 always_ff @(posedge clk) y <= n / $bits(a);
 always_ff @(posedge clk) z <= (~{31'd0, a != b}) >> s;
endmodule
