module n23(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 wire [15:0] pr = a * b; reg [15:0] p [0:3]; integer k; always @(posedge clk) begin for (k = 3; k > 0; k = k - 1) p[k] <= p[k-1]; p[0] <= pr; end assign q = p[3]; assign o = p[i[1:0]];
endmodule
