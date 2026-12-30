module c0(input clk, input [5:0] n, input d, output logic [7:0] m);
 always_ff @(posedge clk) m[4'(n)] <= d;
endmodule
