module ua4(input clk, input [2:0] i, j, input we, input [7:0] d, input [7:0] b, output logic [47:0] y);
 logic [7:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 always_ff @(posedge clk) y <= {b, 32'(m[i] - m[j]), 8'(d)} >> 9;
endmodule
