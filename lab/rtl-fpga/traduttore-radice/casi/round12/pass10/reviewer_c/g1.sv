module g1(input clk, input [63:0] a, b, input c, input [7:0] d, input [15:0] n, output logic o, output logic [7:0] y, output logic [15:0] k);
wire [64:0] s = a - b; wire x = s[64] ^ c;
always @(posedge clk) begin if (x) y <= d; o <= !x; k <= n / $bits(d); end
endmodule
