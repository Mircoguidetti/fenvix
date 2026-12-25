module ua1(input clk, input [2:0] i, j, input we, input [15:0] d, output logic [39:0] y);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 assign y = {32'(m[i] - m[j]), 8'd0} >> 10;
endmodule
