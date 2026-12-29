module g6(input clk, input [15:0] x, input [8:1] v, output logic [1:0] o);
 always_ff @(posedge clk) o <= (x[15:4] == 12'h138 && x[3]) ? v[x - 16'd5000 +: 2] : 2'd0;
endmodule
