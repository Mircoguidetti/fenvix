module t(input clk, input [7:0] d, input [2:0] i, output logic y, output logic r, output logic f);
 always_ff @(posedge clk) begin y<=$past(d[i]); r<=$rose(d[i]); f<=$fell(d[0]); end
endmodule
