//C clk=2
module m8(input clk, input [2:0] p, input signed [3:0] q, input [15:0] d, output logic [15:0] v, output logic [15:0] y);
 always_ff @(posedge clk) begin v[((p >> 1) << 1) +: 2] <= d[1:0]; v[(q & 4'sd6) + 8] <= d[3]; end assign y = d >> (q & 4'sd6);
endmodule
